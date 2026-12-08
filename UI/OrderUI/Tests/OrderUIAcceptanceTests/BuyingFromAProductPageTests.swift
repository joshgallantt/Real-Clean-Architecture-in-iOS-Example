import MoneyTestSupport
import Foundation
import ProductTestSupport
import Testing
import Money
import Order
import Product
@testable import OrderUI
@testable import OrderUITestSupport
import AuthUITestSupport
import Bag
import BagTestSupport
import OrderTestSupport
import SnackbarUI
import SnackbarUITestSupport

@MainActor
@Suite("Buying straight from a product page", .serialized)
struct BuyingFromAProductPageTests {
    @Test("The user who taps Buy Now buys that one product and sees the confirmation")
    func buyNow() async {
        let user = User()
        let button = user.buyNowButton(for: .stocked(id: 1, price: 9.99))

        await button.tapAndSettle()

        #expect(user.confirmed.count == 1)
        #expect(user.confirmed.first?.total == usd(9.99))
        #expect(user.orders.orders.count == 1)
    }

    @Test("The user who taps Buy Now is charged the price on the page, once")
    func chargesThePriceShown() async {
        let user = User()
        let button = user.buyNowButton(for: .stocked(id: 1, price: 24.50))

        await button.tapAndSettle()

        #expect(user.till.amountsAskedFor == [usd(24.50)])
    }

    @Test("The user who taps Buy Now finds their bag left alone — that is the whole point of it")
    func doesNotTouchTheBag() async {
        let user = User()
        user.putInBag(2, quantity: 1, at: 5)
        let button = user.buyNowButton(for: .stocked(id: 1, price: 9.99))

        await button.tapAndSettle()

        #expect(user.bag.bag.items.map(\.productId) == [pid(2)])
    }

    @Test("The user who taps Buy Now as a guest is asked to sign in, and the order goes through once they have")
    func guestIsAskedToSignIn() async {
        let user = User()
        user.isSignedIn = false
        user.signIn.signsIn = true
        let button = user.buyNowButton(for: .stocked(id: 1, price: 9.99))

        await button.tapAndSettle()

        #expect(user.signIn.timesAsked == 1)
        #expect(user.confirmed.count == 1)
    }

    @Test("The user who backs out of signing in as a guest buys nothing and is not nagged")
    func guestWhoBacksOut() async {
        let user = User()
        user.isSignedIn = false
        user.signIn.signsIn = false
        let button = user.buyNowButton(for: .stocked(id: 1, price: 9.99))

        await button.tapAndSettle()

        #expect(user.confirmed.isEmpty)
        #expect(user.orders.orders.isEmpty)
        #expect(user.snackbars.shown.isEmpty)
    }

    @Test("The user whose payment is declined is told so and has no order")
    func declined() async {
        let user = User()
        user.till.outcome = .failure(.declined)
        let button = user.buyNowButton(for: .stocked(id: 1, price: 9.99))

        await button.tapAndSettle()

        #expect(user.confirmed.isEmpty)
        #expect(user.orders.orders.isEmpty)
        #expect(user.snackbars.shown.first?.title == "Payment Declined")
    }

    @Test("The user whose till cannot be reached is offered another try")
    func unavailableOffersRetry() async {
        let user = User()
        user.till.outcome = .failure(.unavailable)
        let button = user.buyNowButton(for: .stocked(id: 1, price: 9.99))

        await button.tapAndSettle()

        #expect(user.snackbars.shown.first?.title == "That Didn't Go Through")
        #expect(user.snackbars.shown.first?.action != nil)
    }

    @Test("The user who tries Buy Now again after the till could not be reached makes the same payment, not a second one")
    func retryingIsOnePayment() async {
        let user = User()
        user.till.outcome = .failure(.unavailable)
        let button = user.buyNowButton(for: .stocked(id: 1, price: 9.99))

        await button.tapAndSettle()
        user.till.outcome = .success(PaymentReference(rawValue: "ref"))
        await button.tapAndSettle()

        #expect(user.till.attemptsAskedAbout.count == 2)
        #expect(Set(user.till.attemptsAskedAbout).count == 1)
        #expect(user.orders.orders.all.count == 1)
    }

    @Test("The user who pays again after a decline makes a new payment")
    func afterADeclineIsANewPayment() async {
        let user = User()
        user.till.outcome = .failure(.declined)
        let button = user.buyNowButton(for: .stocked(id: 1, price: 9.99))

        await button.tapAndSettle()
        await button.tapAndSettle()

        #expect(Set(user.till.attemptsAskedAbout).count == 2)
    }

    @Test("The user who buys the same thing again after it went through makes a new payment")
    func buyingAgainIsANewPayment() async {
        let user = User()
        let button = user.buyNowButton(for: .stocked(id: 1, price: 9.99))

        await button.tapAndSettle()
        await button.tapAndSettle()

        #expect(Set(user.till.attemptsAskedAbout).count == 2)
        #expect(user.orders.orders.all.count == 2)
    }
}
