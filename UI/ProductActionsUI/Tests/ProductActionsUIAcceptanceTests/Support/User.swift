import AuthUITestSupport
import BagTestSupport
import Foundation
import Tracking
import TrackingTestSupport
import Bag
import Product
import ProductTestSupport
import Session
import SessionTestSupport
import StockAlert
import AuthUI
import SnackbarUI
import SnackbarUITestSupport
import StockAlertTestSupport
import TestClock
@testable import ProductActionsUITestSupport
@testable import ProductActionsUI

@MainActor
final class User {
    let product: Product

    private let bagRepository = FakeBagRepository(bag: Bag(items: []))
    private let stockAlertRepository = FakeStockAlertRepository(stockAlerts: StockAlerts(items: []))
    private let session: StubCheckSessionUseCase
    private let auth = SpyAuthPresenting(onSignIn: {})
    private let snackbars = SpySnackbarPresenting()
    private let navigation = SpyProductActionsNavigation()

    init(_ product: Product, signedIn: Bool) {
        self.product = product
        self.session = StubCheckSessionUseCase(signedIn ? Self.shopper : .guest)
    }

    var snackbarTitles: [String] { snackbars.shown.map(\.title) }
    var bagContains: [ProductID] { bagRepository.bag.items.map(\.id) }
    var waitingFor: [ProductID] { stockAlertRepository.stockAlerts.items.map(\.productId) }
    var wasAskedToSignIn: Bool { auth.wasAsked }

    func bagButton() async -> BagButtonViewModel {
        let button = BagButtonViewModel(
            product: product,
            observeBag: DefaultObserveBagUseCase(repository: bagRepository),
            setBagItem: DefaultSetBagItemUseCase(repository: bagRepository),
            navigation: navigation,
            snackbarPresenter: snackbars,
            trackElementView: SpyTrackElementViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase(),
            trackEvent: SpyTrackEventUseCase()
        )
        button.onAppear()
        await until { button.quantity == self.bagRepository.bag.quantity(of: self.product.id) }
        return button
    }

    func stockAlertButton() async -> StockAlertButtonViewModel {
        let button = StockAlertButtonViewModel(
            product: product,
            observeProductHasStockAlert: DefaultObserveProductHasStockAlertUseCase(repository: stockAlertRepository),
            setProductStockAlert: DefaultSetProductStockAlertUseCase(
                repository: stockAlertRepository,
                checkSession: session
            ),
            authPresenter: auth,
            snackbarPresenter: snackbars,
            trackElementView: SpyTrackElementViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase()
        )
        button.onAppear()
        await until { button.isWaiting == self.stockAlertRepository.stockAlerts.contains(productId: self.product.id) }
        return button
    }

    private static let shopper = Session.authenticated(
        .init(id: UserID(rawValue: 42), email: Email("shopper@example.com"), name: PersonName(first: "Ada", last: nil))
    )
}
