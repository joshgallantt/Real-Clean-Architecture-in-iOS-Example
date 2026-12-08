public import Foundation
public import Bag
import Money
public import Product
public import Settings
public import Tracking
import TrackingUI

@MainActor
@Observable
public final class BagScreenViewModel {
    @ObservationIgnored public private(set) var inFlight: Task<Void, Never>?
    private(set) var rows: [BagRow] = []

    private(set) var changes: [BagChangeRow] = []

    public private(set) var bag = Bag(items: [])

    private let navigation: BagNavigation
    private let observeBag: ObserveBagUseCase
    private let setBagItem: SetBagItemUseCase
    private let checkBag: CheckBagUseCase
    private let observeSetting: ObserveSettingUseCase

    private let trackScreenView: TrackScreenViewUseCase
    private let trackElementView: TrackElementViewUseCase
    private let trackElementInteraction: TrackElementInteractionUseCase
    private let trackEvent: TrackEventUseCase

    @ObservationIgnored private var visit = TrackingContext.screen(BagTrackingPlan.screen)

    @ObservationIgnored private var hasReportedBagViewed = false

    @ObservationIgnored private var following: [Task<Void, Never>] = []
    @ObservationIgnored private let firstValues: AsyncStream<Void>
    @ObservationIgnored private let firstValue: AsyncStream<Void>.Continuation
    @ObservationIgnored private var arriving: [Task<Void, Never>] = []

    private var kept = Bag(items: [])
    @ObservationIgnored private var echoes: [Bag] = []
    @ObservationIgnored private var asks = 0

    private var shopSaid = Bag(items: []).checked(against: [], asked: [])

    private var changesOnArrival: [BagChange] = []
    private var showsChanges = true
    private var catalog: [ProductID: Product] = [:]

    var total: Money? { bag.total }

    var isEmpty: Bool { bag.isEmpty }

    var hasChanges: Bool { !changes.isEmpty }

    var itemCountSummary: String {
        bag.itemCount == 1 ? "1 item" : "\(bag.itemCount) items"
    }

    public init(
        navigation: BagNavigation,
        observeBag: ObserveBagUseCase,
        setBagItem: SetBagItemUseCase,
        checkBag: CheckBagUseCase,
        observeSetting: ObserveSettingUseCase,
        trackScreenView: TrackScreenViewUseCase,
        trackElementView: TrackElementViewUseCase,
        trackElementInteraction: TrackElementInteractionUseCase,
        trackEvent: TrackEventUseCase
    ) {
        self.navigation = navigation
        self.observeBag = observeBag
        self.setBagItem = setBagItem
        self.checkBag = checkBag
        self.observeSetting = observeSetting
        self.trackScreenView = trackScreenView
        self.trackElementView = trackElementView
        self.trackElementInteraction = trackElementInteraction
        self.trackEvent = trackEvent
        (firstValues, firstValue) = AsyncStream.makeStream(of: Void.self)
    }

    deinit {
        for task in following + arriving {
            task.cancel()
        }
    }

    public var products: [ProductID: Product] { catalog }

    func didAppear(in context: TrackingContext) {
        visit = context
        hasReportedBagViewed = false
        trackScreenView(context.screen)
    }

    func didSee(_ row: BagRow, in context: TrackingContext) {
        guard let product = row.product, let line = line(row.id) else { return }
        trackElementView(BagTrackingPlan.line, about: [item(line, product: product, quantity: line.quantity)], in: context)
    }

    func didSee(_ row: BagChangeRow, in context: TrackingContext) {
        guard let product = row.product else { return }
        trackElementView(BagTrackingPlan.changeLine, about: [TrackedProduct.item(product)], in: context)
    }

    private func reportBagViewedIfDue() {
        guard !hasReportedBagViewed, !bag.isEmpty else { return }
        hasReportedBagViewed = true
        report(.cartViewed, about: bag.items, in: visit)
    }

    private func tapped(_ element: String, on line: BagItem, quantity: Int, in context: TrackingContext) {
        guard let product = catalog[line.productId] else {
            trackElementInteraction(element, about: [], in: context)
            return
        }
        trackElementInteraction(element, about: [item(line, product: product, quantity: quantity)], in: context)
    }

    private func reportQuantityChange(of line: BagItem, to quantity: Int, in context: TrackingContext) {
        let change = max(quantity, 0) - line.quantity
        guard change != 0, let product = catalog[line.productId] else { return }

        let name: EventName = change > 0 ? .productAdded : .productRemoved
        let items = [item(line, product: product, quantity: abs(change))]
        trackEvent(TrackingEvent(name: name, context: context, items: items, properties: [:]))
    }

    private func report(_ name: EventName, about lines: [BagItem], in context: TrackingContext) {
        let items = lines.compactMap { line in
            catalog[line.productId].map { item(line, product: $0, quantity: line.quantity) }
        }
        guard !items.isEmpty else { return }
        trackEvent(TrackingEvent(name: name, context: context, items: items, properties: [:]))
    }

    private func item(_ line: BagItem, product: Product, quantity: Int) -> TrackedItem {
        TrackedProduct.item(product, price: line.lastKnownPrice, quantity: quantity)
    }

    private func line(_ productId: ProductID) -> BagItem? {
        bag.items.first { $0.id == productId }
    }

    func onAppear() async {
        if following.isEmpty {
            subscribe()
        }
        await everyFirstValue()

        asks += 1
        let ask = asks
        let said = await checkBag()
        guard !Task.isCancelled else { return }

        changesOnArrival = said.changes
        learn(said, isLatest: ask == asks)
    }

    func didDisappear() {
        for line in kept.lines(toBecome: bag) {
            set(line)
        }
        changesOnArrival = []
        render()
    }

    func didChangeQuantity(productId: ProductID, quantity: Int, in context: TrackingContext) {
        if let line = line(productId) {
            let quantity = quantityTheShopCanSupply(of: line, wanting: quantity)
            if quantity != line.quantity {
                let change = quantity - line.quantity
                tapped(change > 0 ? BagTrackingPlan.quantityUp : BagTrackingPlan.quantityDown, on: line, quantity: abs(change), in: context)
                reportQuantityChange(of: line, to: quantity, in: context)
                set(line.withQuantity(quantity))
            }
        }
        startAskingTheShop()
    }

    private func quantityTheShopCanSupply(of line: BagItem, wanting quantity: Int) -> Int {
        guard let product = catalog[line.productId] else { return quantity }
        return min(quantity, product.availability.remaining)
    }

    func didSwipeToDelete(productId: ProductID, in context: TrackingContext) {
        if let line = line(productId) {
            tapped(BagTrackingPlan.swipeRemove, on: line, quantity: line.quantity, in: context)
            report(.productRemoved, about: [line], in: context)
            set(line.withQuantity(0))
        }
        startAskingTheShop()
    }

    func didTapRow(_ row: BagRow, in context: TrackingContext) {
        guard let product = catalog[row.id] else { return }
        if let line = line(row.id) {
            trackElementInteraction(BagTrackingPlan.line, about: [item(line, product: product, quantity: line.quantity)], in: context)
        }
        navigation.openProductDetails(product: product)
    }

    func didTapRow(_ row: BagChangeRow, in context: TrackingContext) {
        guard let product = row.product else { return }
        trackElementInteraction(BagTrackingPlan.changeLine, about: [TrackedProduct.item(product)], in: context)
        navigation.openProductDetails(product: product)
    }

    func didRemoveEverything(in context: TrackingContext) {
        trackElementInteraction(BagTrackingPlan.removeAll, about: [], in: context)
        report(.productRemoved, about: bag.items, in: context)
        for item in bag.items {
            set(item.withQuantity(0))
        }
        startAskingTheShop()
    }

    private func subscribe() {
        let bags = observeBag()
        let settings = observeSetting(.bagChangesSection)
        let firstValue = firstValue

        following.append(Task { [weak self] in
            for await kept in bags {
                self?.hear(kept)
                firstValue.yield()
            }
        })
        following.append(Task { [weak self] in
            for await isOn in settings {
                self?.showsChanges = isOn
                self?.render()
                firstValue.yield()
            }
        })
        let streams = following.count
        arriving.append(Task { [firstValues] in
            var arrived = 0
            for await _ in firstValues {
                arrived += 1
                if arrived == streams { return }
            }
        })
    }

    private func set(_ item: BagItem) {
        setBagItem(item)
        kept = kept.setting(item)
        echoes.append(kept)
        render()
    }

    private func hear(_ bag: Bag) {
        if echoes.first == bag {
            echoes.removeFirst()
            return
        }
        echoes = []
        kept = bag
        render()
    }

    private func everyFirstValue() async {
        for task in arriving {
            await task.value
        }
    }

    private func render() {
        bag = kept.checked(against: shopSaid.products, asked: shopSaid.asked).bag

        rows = bag.items.map { item in
            BagRow(item: item, product: catalog[item.id])
        }

        changes = showsChanges
            ? changesOnArrival.map { BagChangeRow(change: $0, product: catalog[$0.productId]) }
            : []
    }

    private func startAskingTheShop() {
        inFlight?.cancel()
        asks += 1
        let ask = asks
        inFlight = Task { [weak self] in
            guard let self else { return }
            let said = await self.checkBag()
            guard !Task.isCancelled, ask == self.asks else { return }
            self.learn(said, isLatest: true)
        }
    }

    private func learn(_ said: CheckedBag, isLatest: Bool) {
        if isLatest, !said.asked.isEmpty {
            shopSaid = said
        }

        for product in said.products where isLatest || catalog[product.id] == nil {
            catalog[product.id] = product
        }

        let onScreen = Set(kept.items.map(\.id)).union(changesOnArrival.map(\.productId))
        catalog = catalog.filter { onScreen.contains($0.key) }

        render()
        reportBagViewedIfDue()
    }
}
