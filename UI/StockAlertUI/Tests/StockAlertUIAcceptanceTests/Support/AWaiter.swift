import ProductTestSupport
import SnackbarUITestSupport
import Foundation
import Tracking
import TrackingTestSupport
import Product
import StockAlert
import StockAlertTestSupport
@testable import StockAlertUI
@testable import StockAlertUITestSupport

@MainActor
final class AWaiter {
    private let repository = FakeStockAlertRepository()
    private let clearing = SpySetProductStockAlertUseCase()
    let shop = FakeLookUpProductsUseCase()
    let snackbars = SpySnackbarPresenting()

    private lazy var lookups = SpyLookUpProductsUseCaseThatSaysWhenAsked(over: shop)

    private(set) lazy var list = StockAlertProductsViewModel(
        getStockAlertProducts: DefaultGetStockAlertProductsUseCase(repository: repository, lookUpProducts: lookups),
        observeStockAlerts: DefaultObserveStockAlertsUseCase(repository: repository),
        setProductStockAlert: clearing,
        navigation: SpyStockAlertNavigation(),
        snackbarPresenter: snackbars,
        trackScreenView: SpyTrackScreenViewUseCase(),
        trackElementView: SpyTrackElementViewUseCase(),
        trackElementInteraction: SpyTrackElementInteractionUseCase()
    )

    var cleared: [ProductID] {
        clearing.calls.filter { !$0.isOn }.map(\.productId)
    }

    func asksAbout(_ ids: Int...) async throws {
        let askedSoFar = lookups.timesAsked
        try await repository.save(StockAlerts(items: ids.map { StockAlert(productId: pid($0)) }))
        await lookups.asked(times: askedSoFar + 1)
    }

    func settle() async {
        await list.inFlight?.value
    }
}
