public import Foundation
import Product
public import SnackbarUI
public import StockAlert
import ProductUI
public import Tracking

@MainActor
@Observable
public final class StockAlertProductsViewModel {
    @ObservationIgnored private var reloadTask: Task<Void, Never>?
    @ObservationIgnored private var following: [Task<Void, Never>] = []
    @ObservationIgnored public private(set) var inFlight: Task<Void, Never>?
    private(set) var products: [Product] = []
    private(set) var isLoading = false
    @ObservationIgnored private var reloads = 0
    @ObservationIgnored private var isClearing = false

    private let viewStockAlertProducts: ViewStockAlertProductsUseCase
    private let observeStockAlerts: ObserveStockAlertsUseCase
    private let setProductStockAlert: SetProductStockAlertUseCase
    private let navigation: StockAlertNavigation
    private let snackbarPresenter: SnackbarPresenting
    private let trackScreenView: TrackScreenViewUseCase
    private let trackElementView: TrackElementViewUseCase
    private let trackElementInteraction: TrackElementInteractionUseCase
    private let cardTracking: ProductCardTracking

    public init(
        viewStockAlertProducts: ViewStockAlertProductsUseCase,
        observeStockAlerts: ObserveStockAlertsUseCase,
        setProductStockAlert: SetProductStockAlertUseCase,
        navigation: StockAlertNavigation,
        snackbarPresenter: SnackbarPresenting,
        trackScreenView: TrackScreenViewUseCase,
        trackElementView: TrackElementViewUseCase,
        trackElementInteraction: TrackElementInteractionUseCase
    ) {
        self.viewStockAlertProducts = viewStockAlertProducts
        self.observeStockAlerts = observeStockAlerts
        self.setProductStockAlert = setProductStockAlert
        self.navigation = navigation
        self.snackbarPresenter = snackbarPresenter
        self.trackScreenView = trackScreenView
        self.trackElementView = trackElementView
        self.trackElementInteraction = trackElementInteraction
        self.cardTracking = ProductCardTracking(trackElementView: trackElementView, trackElementInteraction: trackElementInteraction)
    }

    deinit {
        for task in following {
            task.cancel()
        }
    }

    var isEmpty: Bool { products.isEmpty }

    var count: Int { products.count }

    let title = "Stock Alerts"

    func onAppear(in context: TrackingContext) async {
        if following.isEmpty {
            let values = observeStockAlerts()
            following.append(Task { [weak self] in
                var alerts = values.makeAsyncIterator()
                guard var heard = await alerts.next() else { return }
                while let latest = await alerts.next() {
                    guard latest != heard else { continue }
                    heard = latest
                    await self?.reloadAfterAChange(in: context)
                }
            })
        }

        await reload(in: context)
    }

    func didConfirmClear(in context: TrackingContext) {
        let losing = products.map(\.id)
        guard !losing.isEmpty, !isClearing else { return }
        isClearing = true
        trackElementInteraction(StockAlertTrackingPlan.clear, about: [StockAlertTrackingPlan.listItem], in: context)
        inFlight = Task { [weak self, setProductStockAlert] in
            for productId in losing {
                await setProductStockAlert(productId: productId, isOn: false)
            }
            self?.isClearing = false
        }
    }

    func didTapViewAll(in context: TrackingContext) {
        trackElementInteraction(StockAlertTrackingPlan.viewAll, about: [StockAlertTrackingPlan.listItem], in: context)
        navigation.openAllStockAlerts(from: context.screen)
    }

    func didAppear(in context: TrackingContext) {
        trackScreenView(context.screen)
    }

    func didSee(_ product: Product, in context: TrackingContext) {
        cardTracking.seen(product, in: context)
    }

    func didSelect(_ product: Product, in context: TrackingContext) {
        cardTracking.selected(product, in: context)
        navigation.openProductDetails(product: product)
    }

    private func show(_ snackbar: Snackbar, in context: TrackingContext) {
        trackElementView(snackbar.trackingName, about: [], in: context)
        snackbarPresenter.show(snackbar)
    }

    private func reloadAfterAChange(in context: TrackingContext) async {
        await startReloading(in: context).value
    }

    @discardableResult
    private func startReloading(in context: TrackingContext) -> Task<Void, Never> {
        reloadTask?.cancel()
        isLoading = true

        let task = Task { [weak self] in
            guard let self else { return }
            await self.reload(in: context)
        }
        reloadTask = task
        inFlight = task
        return task
    }

    private func reload(in context: TrackingContext) async {
        isLoading = true
        reloads += 1
        let reload = reloads

        let result = await viewStockAlertProducts()
        guard reload == reloads, !Task.isCancelled else { return }

        switch result {
        case .success(let loaded):
            products = loaded

        case .failure:
            show(Snackbar(
                title: "Stock Alerts Won't Load",
                message: "Check your signal and give it another go.",
                icon: "wifi.exclamationmark",
                action: .retry { [weak self] in self?.startReloading(in: context) }
            ), in: context)
        }

        isLoading = false
    }
}
