import MoneyTestSupport
import AuthUITestSupport
import BagTestSupport
import OrderTestSupport
import ProductTestSupport
import SessionTestSupport
import SnackbarUITestSupport
import Foundation
import Tracking
import TrackingTestSupport
import Bag
import Money
import Order
import Product
import Session
import AuthUI
import SnackbarUI
@testable import OrderUI

@MainActor
final class User {
    let orders = FakeOrderRepository()
    let bag = FakeBagRepository(bag: Bag(items: []))
    let till = SpyPaymentService()
    let shop = FakeLookUpProductsUseCase()
    let snackbars = SpySnackbarPresenting()

    private(set) lazy var signIn = SpyAuthPresenting { [weak self] in self?.isSignedIn = true }

    private(set) var confirmed: [Order] = []

    private var shopSaid = Bag(items: []).checked(against: [], asked: [])

    var isSignedIn: Bool {
        get { sessions.session != .guest }
        set { sessions.session = newValue ? User.signedIn : .guest }
    }

    private let sessions = StubCheckSessionUseCase(User.signedIn)

    private static let signedIn = Session.authenticated(
        .init(
            id: UserID(rawValue: 1),
            email: Email("shopper@example.com"),
            name: PersonName(first: "Ada", last: nil)
        )
    )

    private var placeOrder: PlaceOrderUseCase {
        DefaultPlaceOrderUseCase(
            repository: orders,
            payment: till,
            checkSession: sessions
        )
    }

    func buyNowButton(for product: Product) -> BuyNowButtonViewModel {
        BuyNowButtonViewModel(
            product: product,
            placeOrder: placeOrder,
            authPresenter: signIn,
            snackbarPresenter: snackbars,
            confirm: { [weak self] order, _ in self?.confirmed.append(order) },
            trackElementView: SpyTrackElementViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase(),
            trackEvent: SpyTrackEventUseCase()
        )
    }

    func checkoutButton() -> CheckoutButtonViewModel {
        CheckoutButtonViewModel(
            bag: { [unowned self] in bagOnScreen },
            placeOrder: placeOrder,
            setBagItem: DefaultSetBagItemUseCase(repository: bag),
            authPresenter: signIn,
            snackbarPresenter: snackbars,
            confirm: { [weak self] order, _ in self?.confirmed.append(order) },
            products: { [:] },
            trackElementView: SpyTrackElementViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase(),
            trackEvent: SpyTrackEventUseCase()
        )
    }

    private var bagOnScreen: Bag {
        bag.bag.checked(against: shopSaid.products, asked: shopSaid.asked).bag
    }

    func putInBag(_ id: Int, quantity: Int, at price: Decimal) {
        bag.save(
            bag.bag.setting(
                BagItem(productId: pid(id), quantity: quantity, lastKnownPrice: usd(price), dateAdded: Date())
            )
        )
    }

    func theShopNowSells(_ products: Product...) {
        shop.stock = products.map(OnTheShelf.init(product:))
    }

    func looksInTheirBag() async {
        shopSaid = await DefaultCheckBagUseCase(repository: bag, lookUpProducts: shop)()
    }
}
