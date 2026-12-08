public import Foundation
public import Bag
public import Product
public import SnackbarUI
public import Tracking
import TrackingUI

@MainActor
@Observable
public final class BagButtonViewModel {
    private(set) var quantity = 0

    private let product: Product
    private let observeBag: ObserveBagUseCase
    private let setBagItem: SetBagItemUseCase
    private let navigation: ProductActionsNavigation
    private let snackbarPresenter: SnackbarPresenting
    private let trackElementView: TrackElementViewUseCase
    private let trackElementInteraction: TrackElementInteractionUseCase
    private let trackEvent: TrackEventUseCase
    @ObservationIgnored private var following: [Task<Void, Never>] = []

    public init(
        product: Product,
        observeBag: ObserveBagUseCase,
        setBagItem: SetBagItemUseCase,
        navigation: ProductActionsNavigation,
        snackbarPresenter: SnackbarPresenting,
        trackElementView: TrackElementViewUseCase,
        trackElementInteraction: TrackElementInteractionUseCase,
        trackEvent: TrackEventUseCase
    ) {
        self.product = product
        self.observeBag = observeBag
        self.setBagItem = setBagItem
        self.navigation = navigation
        self.snackbarPresenter = snackbarPresenter
        self.trackElementView = trackElementView
        self.trackElementInteraction = trackElementInteraction
        self.trackEvent = trackEvent
    }

    deinit {
        for task in following {
            task.cancel()
        }
    }

    func onAppear() {
        guard following.isEmpty else { return }

        let productId = product.id
        let bags = observeBag()
        following.append(Task { [weak self] in
            for await bag in bags {
                self?.show(bag.quantity(of: productId))
            }
        })
    }

    func didTap(in context: TrackingContext) {
        guard product.availability.isAvailable else { return }
        trackElementInteraction(ProductActionsTrackingPlan.addToBag, about: [item], in: context)
        addToBag(in: context)
    }

    private var item: TrackedItem { TrackedProduct.item(product) }

    private func show(_ quantity: Int) {
        guard quantity != self.quantity else { return }
        self.quantity = quantity
    }

    private func addToBag(in context: TrackingContext) {
        let one = BagItem(productId: product.id, quantity: 1, lastKnownPrice: product.price, dateAdded: Date())
        let held = quantity + 1
        setBagItem(one.withQuantity(held))
        show(held)
        trackEvent(added(one, in: context))

        let snackbar = Snackbar(
            title: "In the Bag",
            message: "It'll be there when you're ready.",
            icon: "bag.fill",
            action: .view { [navigation, trackElementInteraction] in
                trackElementInteraction(ProductActionsTrackingPlan.viewBag, about: [], in: context)
                navigation.switchToBagTab()
            }
        )
        trackElementView(snackbar.trackingName, about: [item], in: context)
        snackbarPresenter.show(snackbar)
    }

    private func added(_ line: BagItem, in context: TrackingContext) -> TrackingEvent {
        TrackingEvent(
            name: .productAdded,
            context: context,
            items: [TrackedProduct.item(product, price: line.lastKnownPrice, quantity: line.quantity)],
            properties: [:]
        )
    }
}
