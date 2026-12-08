import MoneyTestSupport
import Foundation
import ProductTestSupport
import Testing
import Bag
import Money
import Product

@MainActor
@Suite("A change is told once", .timeLimit(.minutes(1)))
struct AChangeIsToldOnceTests {
    @Test("The user who only looks keeps nothing: the bag is still the one they last saw")
    func lookingKeepsNothing() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)
        user.theShopNowSells(shopSells(1, at: 12.99, remaining: 10))

        await user.looks()

        #expect(user.bag.total == usd(9.99))
    }

    @Test("The user who looks again before leaving is told the same thing")
    func stillToldUntilTheyLeave() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)
        user.theShopNowSells(shopSells(1, at: 12.99, remaining: 10))
        await user.looks()

        await user.looks()

        #expect(user.shown.changes == [.priceWentUp(productId: pid(1), from: usd(9.99), to: usd(12.99))])
    }

    @Test("The user who leaves keeps the bag as they saw it, so there is nothing to tell them next time")
    func leavingKeepsWhatTheySaw() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)
        user.theShopNowSells(shopSells(1, at: 12.99, remaining: 10))
        await user.visits()

        await user.looks()

        #expect(user.bag.total == usd(12.99))
        #expect(user.shown.changes.isEmpty)
        #expect(user.shown.bag.total == usd(12.99))
    }

    @Test("The user who has seen that something sold out no longer keeps it in the bag, and is not told again")
    func soldOutIsToldOnce() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 10)
        await user.choose(productId: 2, atPrice: 20)
        user.theShopNowSells(shopHasSoldOutOf(1, at: 1), shopSells(2, at: 20, remaining: 10))
        await user.visits()

        await user.looks()

        #expect(user.bag.items.map(\.id) == [pid(2)])
        #expect(user.shown.changes.isEmpty)
    }

    @Test("The user keeps a line cut to what was left at what was left")
    func cutIsKept() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 10)
        await user.changeQuantity(ofProductId: 1, to: 5)
        user.theShopNowSells(shopSells(1, at: 10, remaining: 2))

        await user.visits()

        #expect(user.bag.quantity(of: pid(1)) == 2)
    }

    @Test("The user reads a price that moved twice before they looked as one move from what they knew")
    func twoMovesReadAsOne() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 10)

        user.theShopNowSells(shopSells(1, at: 12, remaining: 10))
        user.theShopNowSells(shopSells(1, at: 15, remaining: 10))
        await user.looks()

        #expect(user.shown.changes == [.priceWentUp(productId: pid(1), from: usd(10), to: usd(15))])
        #expect(user.shown.bag.total == usd(15))
    }

    @Test("The user reads a price that moved again before they left as still one move from what they knew")
    func movedAgainBeforeLeaving() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 10)
        user.theShopNowSells(shopSells(1, at: 12, remaining: 10))
        await user.looks()

        user.theShopNowSells(shopSells(1, at: 15, remaining: 10))
        await user.looks()

        #expect(user.shown.changes == [.priceWentUp(productId: pid(1), from: usd(10), to: usd(15))])
    }

    @Test("The user has no news of a price that goes up and comes back down before they look")
    func moveAndMoveBack() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 10)
        user.theShopNowSells(shopSells(1, at: 12, remaining: 10))
        await user.looks()

        user.theShopNowSells(shopSells(1, at: 10, remaining: 10))
        await user.looks()

        #expect(user.shown.changes.isEmpty)
        #expect(user.shown.bag.total == usd(10))
    }

    @Test("The user who has seen a move is told the next one from the price they were shown")
    func nextMoveStartsFromWhatTheySaw() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 10)
        user.theShopNowSells(shopSells(1, at: 12, remaining: 10))
        await user.visits()

        user.theShopNowSells(shopSells(1, at: 15, remaining: 10))
        await user.looks()

        #expect(user.shown.changes == [.priceWentUp(productId: pid(1), from: usd(12), to: usd(15))])
    }

    @Test("The user whose visit never reached the shop keeps the bag exactly as it was")
    func aVisitThatNeverReachedTheShop() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 10)
        user.theShopNowSells(shopSells(1, at: 12, remaining: 10))

        await user.looksWhileTheShopCannotBeReached()
        await user.leaves()
        await user.looks()

        #expect(user.bag.total == usd(10))
        #expect(user.shown.changes == [.priceWentUp(productId: pid(1), from: usd(10), to: usd(12))])
    }

    @Test("The user simply has in their bag something that sold out and came back before they looked again")
    func soldOutAndBackBeforeLeaving() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 10)
        user.theShopNowSells(shopHasSoldOutOf(1, at: 1))
        await user.looks()

        user.theShopNowSells(shopSells(1, at: 10, remaining: 10))
        await user.looks()

        #expect(user.shown.changes.isEmpty)
        #expect(user.shown.bag.total == usd(10))
    }

    @Test("The user who closed the app before leaving the bag is still told when they open it again")
    func closingTheAppIsNotLeaving() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)
        user.theShopNowSells(shopSells(1, at: 12.99, remaining: 10))
        await user.looks()

        let returning = await user.leaveAndComeBack()
        returning.theShopNowSells(shopSells(1, at: 12.99, remaining: 10))
        await returning.looks()

        #expect(returning.shown.changes == [.priceWentUp(productId: pid(1), from: usd(9.99), to: usd(12.99))])
    }

    @Test("The user still keeps what they saw after the app is closed and opened")
    func whatTheySawSurvivesLeaving() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)
        user.theShopNowSells(shopSells(1, at: 12.99, remaining: 10))
        await user.visits()

        let returning = await user.leaveAndComeBack()
        returning.theShopNowSells(shopSells(1, at: 12.99, remaining: 10))
        await returning.looks()

        #expect(returning.bag.total == usd(12.99))
        #expect(returning.shown.changes.isEmpty)
    }
}
