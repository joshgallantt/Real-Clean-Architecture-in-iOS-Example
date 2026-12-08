import MoneyTestSupport
import Foundation
import ProductTestSupport
import Testing
import Bag
import Money
import Product

@MainActor
@Suite("Being told what the shop changed")
struct BeingToldWhatChangedTests {
    @Test("The user is told nothing by a shop asking the same prices")
    func nothingChanged() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)

        user.theShopNowSells(shopSells(1, at: 9.99, remaining: 10))
        await user.looks()

        #expect(user.shown.changes.isEmpty)
        #expect(user.shown.bag.total == usd(9.99))
    }

    @Test("The user is told a price went up, and the bag they are shown is worth the new price")
    func priceWentUp() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)

        user.theShopNowSells(shopSells(1, at: 12.99, remaining: 10))
        await user.looks()

        #expect(user.shown.changes == [.priceWentUp(productId: pid(1), from: usd(9.99), to: usd(12.99))])
        #expect(user.shown.bag.total == usd(12.99))
    }

    @Test("The user is passed on a price that came down, and gets the better one")
    func priceWentDown() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)

        user.theShopNowSells(shopSells(1, at: 4.99, remaining: 10))
        await user.looks()

        #expect(user.shown.changes == [.priceWentDown(productId: pid(1), from: usd(9.99), to: usd(4.99))])
        #expect(user.shown.bag.total == usd(4.99))
    }

    @Test("The user is told something has sold out, and it is not in the bag they are shown")
    func soldOut() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)

        user.theShopNowSells(shopHasSoldOutOf(1, at: 1))
        await user.looks()

        #expect(user.shown.changes == [.soldOut(productId: pid(1))])
        #expect(user.shown.bag.isEmpty)
    }

    @Test("The user loses from the bag something the shop no longer answers about, and is told nothing")
    func stoppedSelling() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)

        user.theShopNowSells()
        await user.looks()

        #expect(user.shown.bag.isEmpty)
        #expect(user.shown.changes.isEmpty)
    }

    @Test("The user is told of a sell-out and not of something stopped, because only one can be waited for")
    func toldApart() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)
        await user.choose(productId: 2, atPrice: 5)

        user.theShopNowSells(shopHasSoldOutOf(1, at: 1))
        await user.looks()

        #expect(user.shown.changes == [.soldOut(productId: pid(1))])
        #expect(user.shown.bag.isEmpty)
    }

    @Test("The user is not told what something's price did on the way out")
    func soldOutAndRepriced() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)

        user.theShopNowSells(shopHasSoldOutOf(1, at: 12.99))
        await user.looks()

        #expect(user.shown.changes == [.soldOut(productId: pid(1))])
    }

    @Test("The user whose look never reached the shop is told nothing about anything")
    func theShopWasNotReached() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)
        await user.choose(productId: 2, atPrice: 49.99)

        await user.looksWhileTheShopCannotBeReached()

        #expect(user.shown.changes.isEmpty)
        #expect(user.shown.bag.total == usd(59.98))
    }

    @Test("The user sees something asked about and not described as something the shop stopped selling")
    func silenceMeansStopped() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)
        await user.choose(productId: 2, atPrice: 49.99)

        user.theShopNowSells(shopSells(2, at: 49.99, remaining: 10))
        await user.looks()

        #expect(user.shown.bag.items.map(\.id) == [pid(2)])
        #expect(user.shown.bag.total == usd(49.99))
        #expect(user.shown.changes.isEmpty)
    }

    @Test("The user whose bag the shop has emptied sees it empty, and is told why")
    func everythingWent() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)
        await user.choose(productId: 2, atPrice: 49.99)

        user.theShopNowSells(shopHasSoldOutOf(1, at: 1), shopHasSoldOutOf(2, at: 1))
        await user.looks()

        #expect(user.shown.bag.isEmpty)
        #expect(user.shown.bag.total == nil)
        #expect(Set(user.shown.changes) == [.soldOut(productId: pid(1)), .soldOut(productId: pid(2))])
    }

    @Test("The user away a long time hears about everything that moved, and nothing that did not")
    func aLotHasHappened() async {
        let user = User()
        for (id, price) in [(1, Decimal(9.99)), (2, 49.99), (3, 19.99), (4, 5.99)] {
            await user.choose(productId: id, atPrice: price)
        }

        user.theShopNowSells(
            shopSells(1, at: 12.99, remaining: 10),
            shopHasSoldOutOf(2, at: 1),
            shopSells(3, at: 19.99, remaining: 10),
            shopHasSoldOutOf(4, at: 1)
        )
        await user.looks()

        #expect(Set(user.shown.changes) == [
            .priceWentUp(productId: pid(1), from: usd(9.99), to: usd(12.99)),
            .soldOut(productId: pid(2)),
            .soldOut(productId: pid(4))
        ])
        #expect(Set(user.shown.bag.items.map(\.id)) == [pid(1), pid(3)])
    }

    @Test("The user with an empty bag has nothing to be told about")
    func emptyBag() async {
        let user = User()

        user.theShopNowSells(shopHasSoldOutOf(1, at: 1))
        await user.looks()

        #expect(user.shown.bag.isEmpty)
        #expect(user.shown.changes.isEmpty)
    }
}
