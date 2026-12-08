import MoneyTestSupport
import Foundation
import ProductTestSupport
import Testing
import Bag
import Money

@MainActor
@Suite("Using the bag")
struct UsingTheBagTests {
    @Test("The user chooses two things and their bag is worth what they agreed to pay")
    func choosesTwoThings() async {
        let user = User()

        await user.choose(productId: 1, atPrice: 9.99)
        await user.choose(productId: 2, atPrice: 49.99)

        #expect(user.bag.itemCount == 2)
        #expect(user.bag.total == usd(59.98))
    }

    @Test("The user sees prices added up exactly, so a total is never a hair off what the lines say")
    func totalsAreExact() async {
        let user = User()

        await user.choose(productId: 1, atPrice: 0.07)
        await user.changeQuantity(ofProductId: 1, to: 3)
        await user.choose(productId: 2, atPrice: 9.99)

        #expect(user.bag.total == usd(10.20))
    }

    @Test("The user who chooses the same thing twice has one line with two of it")
    func choosesTheSameThingTwice() async {
        let user = User()

        await user.choose(productId: 1, atPrice: 9.99)
        await user.choose(productId: 1, atPrice: 9.99)

        #expect(user.bag.items.count == 1)
        #expect(user.bag.total == usd(19.98))
    }

    @Test("The user who takes a second one at today's price moves the whole line to today's price")
    func takingAnotherReprices() async {
        let user = User()

        await user.choose(productId: 1, atPrice: 4.99)
        await user.choose(productId: 1, atPrice: 9.99)

        #expect(user.bag.total == usd(19.98))
    }

    @Test("The user who takes three of one thing has three items, not one")
    func itemCountCountsEachOne() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)

        await user.changeQuantity(ofProductId: 1, to: 3)

        #expect(user.bag.items.count == 1)
        #expect(user.bag.itemCount == 3)
    }

    @Test("The user who takes more of something pays proportionally more")
    func changesQuantity() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)

        await user.changeQuantity(ofProductId: 1, to: 3)

        #expect(user.bag.total == usd(29.97))
    }

    @Test("The user who changes how many leaves the price alone")
    func quantityChangeKeepsThePrice() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 4.99)

        await user.changeQuantity(ofProductId: 1, to: 3)

        #expect(user.bag.total == usd(14.97))
    }

    @Test("The user finds the newest thing they chose at the top of the bag")
    func newestFirst() async {
        let user = User()

        await user.choose(productId: 1, atPrice: 1)
        await user.choose(productId: 2, atPrice: 2)

        #expect(user.bag.items.map(\.id) == [pid(2), pid(1)])
    }

    @Test("The user who puts something back leaves the rest of the bag alone")
    func removesSomething() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)
        await user.choose(productId: 2, atPrice: 49.99)

        await user.remove(productId: 1)

        #expect(user.bag.items.map(\.id) == [pid(2)])
        #expect(user.bag.total == usd(49.99))
    }

    @Test("The user who asks for none of something has put it back")
    func askingForNoneRemoves() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)

        await user.changeQuantity(ofProductId: 1, to: 0)

        #expect(user.bag.isEmpty)
    }

    @Test("The user who empties the bag has one worth nothing at all, not zero of something")
    func emptiedBag() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)

        await user.remove(productId: 1)

        #expect(user.bag.isEmpty)
        #expect(user.bag.total == nil)
    }

    @Test("The user who changes how many of something they never chose changes nothing")
    func changingSomethingNotThere() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)

        await user.changeQuantity(ofProductId: 99, to: 5)

        #expect(user.bag.items.map(\.id) == [pid(1)])
        #expect(user.bag.total == usd(9.99))
    }

    @Test("The user who puts back something that was never in the bag changes nothing")
    func removingSomethingNotThere() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)

        await user.remove(productId: 99)

        #expect(user.bag.items.map(\.id) == [pid(1)])
    }
}
