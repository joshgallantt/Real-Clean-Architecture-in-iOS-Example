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
@Suite("Checking out the bag", .serialized)
struct CheckingOutTheBagTests {
    @Test("The user who checks out buys everything in the bag, at the prices the bag was showing")
    func buysTheWholeBag() async {
        let user = User()
        user.putInBag(1, quantity: 2, at: 9.99)
        user.putInBag(2, quantity: 1, at: 5)
        let button = user.checkoutButton()

        await button.tapAndSettle()

        #expect(user.till.amountsAskedFor == [usd(24.98)])
        #expect(user.confirmed.first?.total == usd(24.98))
        #expect(user.confirmed.first?.itemCount == 3)
    }

    @Test("The user who has checked out has an empty bag afterwards")
    func emptiesTheBag() async {
        let user = User()
        user.putInBag(1, quantity: 1, at: 9.99)
        let button = user.checkoutButton()

        await button.tapAndSettle()

        #expect(user.bag.bag.isEmpty)
    }

    @Test("The user whose payment is declined at checkout finds the bag exactly as it was")
    func declinedKeepsTheBag() async {
        let user = User()
        user.putInBag(1, quantity: 2, at: 9.99)
        user.till.outcome = .failure(.declined)
        let button = user.checkoutButton()

        await button.tapAndSettle()

        #expect(user.bag.bag.quantity(of: pid(1)) == 2)
        #expect(user.orders.orders.isEmpty)
        #expect(user.snackbars.shown.first?.title == "Payment Declined")
    }

    @Test("The user whose till cannot be reached at checkout finds the bag left alone too")
    func unavailableKeepsTheBag() async {
        let user = User()
        user.putInBag(1, quantity: 1, at: 9.99)
        user.till.outcome = .failure(.unavailable)
        let button = user.checkoutButton()

        await button.tapAndSettle()

        #expect(user.bag.bag.isEmpty == false)
    }

    @Test("The user who checks out again after the till could not be reached makes the same payment, not a second one")
    func retryingIsOnePayment() async {
        let user = User()
        user.putInBag(1, quantity: 1, at: 9.99)
        user.till.outcome = .failure(.unavailable)
        let button = user.checkoutButton()

        await button.tapAndSettle()
        user.till.outcome = .success(PaymentReference(rawValue: "ref"))
        await button.tapAndSettle()

        #expect(user.till.attemptsAskedAbout.count == 2)
        #expect(Set(user.till.attemptsAskedAbout).count == 1)
        #expect(user.orders.orders.all.count == 1)
    }

    @Test("The user whose bag changed before trying again makes a new payment")
    func aChangedBagIsANewPayment() async {
        let user = User()
        user.putInBag(1, quantity: 1, at: 9.99)
        user.till.outcome = .failure(.unavailable)
        let button = user.checkoutButton()

        await button.tapAndSettle()
        user.putInBag(2, quantity: 1, at: 5)
        await button.tapAndSettle()

        #expect(Set(user.till.attemptsAskedAbout).count == 2)
    }

    @Test("The user whose bag holds something that got dearer is charged the price they were shown")
    func chargedThePriceShown() async {
        let user = User()
        user.putInBag(1, quantity: 2, at: 9.99)
        user.theShopNowSells(.stocked(id: 1, price: 12.99))
        await user.looksInTheirBag()
        let button = user.checkoutButton()

        #expect(button.totalLabel == usd(25.98).formatted())
        await button.tapAndSettle()

        #expect(user.till.amountsAskedFor == [usd(25.98)])
        #expect(user.confirmed.first?.lines == [OrderLine(productId: pid(1), quantity: 2, pricePaid: usd(12.99))])
    }

    @Test("The user does not order something the shop has sold out of, and still orders the rest of the bag")
    func soldOutIsNotOrdered() async {
        let user = User()
        user.putInBag(1, quantity: 1, at: 9.99)
        user.putInBag(2, quantity: 1, at: 5)
        user.theShopNowSells(.stocked(id: 1, price: 9.99), .fixture(id: 2, price: 5, category: "beauty", availability: .outOfStock))
        await user.looksInTheirBag()
        let button = user.checkoutButton()

        await button.tapAndSettle()

        #expect(user.till.amountsAskedFor == [usd(9.99)])
        #expect(user.confirmed.first?.lines.map(\.productId) == [pid(1)])
    }

    @Test("The user orders no more of anything than the shop has left")
    func onlyWhatIsLeftIsOrdered() async {
        let user = User()
        user.putInBag(1, quantity: 5, at: 10)
        user.theShopNowSells(.fixture(id: 1, price: 10, category: "beauty", availability: .inStock(remaining: 2)))
        await user.looksInTheirBag()
        let button = user.checkoutButton()

        await button.tapAndSettle()

        #expect(user.till.amountsAskedFor == [usd(20)])
        #expect(user.confirmed.first?.itemCount == 2)
    }

    @Test("The user is not kept from checking out by anything the shop changed while there is still something to buy")
    func changesDoNotBlockTheCheckout() async {
        let user = User()
        user.putInBag(1, quantity: 5, at: 9.99)
        user.putInBag(2, quantity: 1, at: 5)
        user.theShopNowSells(
            .fixture(id: 1, price: 12.99, category: "beauty", availability: .inStock(remaining: 1)),
            .soldOut(id: 2)
        )
        await user.looksInTheirBag()
        let button = user.checkoutButton()

        #expect(button.isEmpty == false)
        await button.tapAndSettle()

        #expect(user.confirmed.count == 1)
    }

    @Test("The user whose bag holds only what has sold out has nothing to check out")
    func nothingLeftToBuy() async {
        let user = User()
        user.putInBag(1, quantity: 1, at: 9.99)
        user.theShopNowSells(.soldOut(id: 1))
        await user.looksInTheirBag()
        let button = user.checkoutButton()

        #expect(button.isEmpty)
    }

    @Test("The user finds what they bought out of the bag afterwards, whatever price it had been kept at")
    func emptiesWhatWasBought() async {
        let user = User()
        user.putInBag(1, quantity: 1, at: 9.99)
        user.theShopNowSells(.stocked(id: 1, price: 12.99))
        await user.looksInTheirBag()
        let button = user.checkoutButton()

        await button.tapAndSettle()

        #expect(user.bag.bag.isEmpty)
        #expect(button.isEmpty)
    }

    @Test("The user reads on the checkout button what it is about to charge")
    func showsTheTotal() async {
        let user = User()
        user.putInBag(1, quantity: 2, at: 10)
        let button = user.checkoutButton()

        #expect(button.totalLabel == usd(20).formatted())
        #expect(button.isEmpty == false)
    }

    @Test("The user with an empty bag has nothing to check out")
    func emptyBag() async {
        let user = User()
        let button = user.checkoutButton()

        #expect(button.isEmpty)
    }

    @Test("The user who checks out as a guest is asked to sign in, and keeps their bag if they back out")
    func guestWhoBacksOutKeepsTheirBag() async {
        let user = User()
        user.putInBag(1, quantity: 1, at: 9.99)
        user.isSignedIn = false
        user.signIn.signsIn = false
        let button = user.checkoutButton()

        await button.tapAndSettle()

        #expect(user.signIn.timesAsked == 1)
        #expect(user.bag.bag.isEmpty == false)
        #expect(user.orders.orders.isEmpty)
    }
}
