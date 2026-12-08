import MoneyTestSupport
import BagTestSupport
import Foundation
import ProductTestSupport
import Testing
import Tracking
import Bag
import Money
import Product
@testable import BagUITestSupport
@testable import BagUI

@MainActor
@Suite("Looking in the bag", .serialized)
struct LookingInTheBagTests {
    private func makeShop(items: [BagItem], catalog: [Product]) -> FakeShop {
        FakeShop(bag: Bag(items: items), catalog: catalog)
    }

    private func shopWithProductOneInTheBag(catalog: [Product]) -> FakeShop {
        makeShop(items: [oneJustAdded(1, price: 9.99)], catalog: catalog)
    }

    @Test("The user who opens the bag has the shop asked about everything in it")
    func opening() async {
        let shop = shopWithProductOneInTheBag(catalog: [.ordinary(id: 1)])
        let user = User(shop: shop)
        let viewModel = user.bagScreen

        await viewModel.onAppear()

        #expect(shop.lookups == [[pid(1)]])
    }

    @Test("The user who opens the bag again has the shop asked again — coming back after a while is the whole point")
    func openingAgain() async {
        let shop = shopWithProductOneInTheBag(catalog: [.ordinary(id: 1)])
        let user = User(shop: shop)
        let viewModel = user.bagScreen
        await viewModel.onAppear()

        await viewModel.onAppear()

        #expect(shop.lookups == [[pid(1)], [pid(1)]])
    }

    @Test("The user who changes how many has the shop asked again")
    func changingQuantityAsks() async {
        let shop = shopWithProductOneInTheBag(catalog: [.ordinary(id: 1)])
        let user = User(shop: shop)
        let viewModel = user.bagScreen
        await viewModel.onAppear()

        viewModel.didChangeQuantity(productId: pid(1), quantity: 3, in: inTheBag)
        await viewModel.inFlight?.value

        #expect(shop.lookups.count == 2)
        #expect(shop.currentBag.quantity(of: pid(1)) == 3)
    }

    @Test("The user who takes something out has the shop asked again")
    func removingAsks() async {
        let shop = makeShop(
            items: [
                bagItem(1, quantity: 1, price: 9.99, addedAt: .distantPast),
                bagItem(2, quantity: 1, price: 5, addedAt: .now)
            ],
            catalog: [.ordinary(id: 1), .stocked(id: 2, price: 5)]
        )
        let user = User(shop: shop)
        let viewModel = user.bagScreen
        await viewModel.onAppear()

        viewModel.didSwipeToDelete(productId: pid(2), in: inTheBag)
        await viewModel.inFlight?.value

        #expect(shop.currentBag.items.map(\.id) == [pid(1)])
        #expect(viewModel.rows.map(\.id) == [pid(1)])
        #expect(shop.lookups.count == 2)
    }

    @Test("The user sees rows from the bag before the shop answers, and a total that never waits")
    func rowsDoNotWaitForTheCatalog() async {
        let shop = shopWithProductOneInTheBag(catalog: [.ordinary(id: 1)])
        shop.holdTheNextLookup()
        let user = User(shop: shop)
        let viewModel = user.bagScreen

        let appearing = Task { await viewModel.onAppear() }
        await shop.untilAsked()

        #expect(viewModel.rows.map(\.id) == [pid(1)])
        #expect(viewModel.rows.first?.product?.title == nil)
        #expect(viewModel.total == usd(9.99))

        shop.answerNow()
        await appearing.value
    }

    @Test("The user sees names and pictures once the shop answers")
    func namesArriveLater() async {
        let shop = shopWithProductOneInTheBag(catalog: [.ordinary(id: 1)])
        let user = User(shop: shop)
        let viewModel = user.bagScreen

        await viewModel.onAppear()

        #expect(viewModel.rows.first?.product?.title == "Product 1")
    }

    @Test("The user whose shop asks the same prices is told nothing, and sees the bag as it was kept")
    func nothingChanged() async {
        let shop = shopWithProductOneInTheBag(catalog: [.ordinary(id: 1)])
        let user = User(shop: shop)
        let viewModel = user.bagScreen

        await viewModel.onAppear()

        #expect(viewModel.hasChanges == false)
        #expect(viewModel.rows.map(\.lineTotal) == [usd(9.99)])
    }

    @Test("The user sees today's price on a line, and a total that is what the lines add up to")
    func linesShowTodaysPrice() async {
        let shop = makeShop(
            items: [bagItem(1, quantity: 2, price: 9.99, addedAt: Date())],
            catalog: [.stocked(id: 1, price: 12.99)]
        )
        let user = User(shop: shop)
        let viewModel = user.bagScreen

        await viewModel.onAppear()

        #expect(viewModel.rows.map(\.unitPrice) == [usd(12.99)])
        #expect(viewModel.rows.map(\.lineTotal) == [usd(25.98)])
        #expect(viewModel.total == usd(25.98))
    }

    @Test("The user sees no more on a line than the shop has left")
    func linesAreCappedToWhatIsLeft() async {
        let shop = makeShop(
            items: [bagItem(1, quantity: 5, price: 10, addedAt: Date())],
            catalog: [.fixture(id: 1, price: 10, category: "beauty", availability: .inStock(remaining: 2))]
        )
        let user = User(shop: shop)
        let viewModel = user.bagScreen

        await viewModel.onAppear()

        #expect(viewModel.rows.map(\.quantity) == [2])
        #expect(viewModel.total == usd(20))
        #expect(viewModel.itemCountSummary == "2 items")
    }

    @Test("The user sees something sold out listed as a change, not as a line")
    func soldOutIsNotALine() async {
        let shop = shopWithProductOneInTheBag(catalog: [.soldOut(id: 1)])
        let user = User(shop: shop)
        let viewModel = user.bagScreen

        await viewModel.onAppear()

        #expect(viewModel.rows.isEmpty)
        #expect(viewModel.isEmpty)
        #expect(viewModel.changes.map(\.id) == [.soldOut(productId: pid(1))])
    }

    @Test("The user finds something the shop no longer answers about gone quietly, with nothing said about it")
    func stoppedSellingSaysNothing() async {
        let shop = makeShop(
            items: [oneJustAdded(1, price: 9.99), oneJustAdded(2, price: 5)],
            catalog: [.soldOut(id: 1)]
        )
        let user = User(shop: shop)
        let viewModel = user.bagScreen

        await viewModel.onAppear()

        #expect(viewModel.changes.map(\.id) == [.soldOut(productId: pid(1))])
        #expect(viewModel.isEmpty)
    }

    @Test("The user whose shop answers and describes nothing finds it has stopped selling all of it")
    func answeringWithNothingMeansStopped() async {
        let shop = shopWithProductOneInTheBag(catalog: [])
        let user = User(shop: shop)
        let viewModel = user.bagScreen

        await viewModel.onAppear()

        #expect(viewModel.isEmpty)
        #expect(viewModel.hasChanges == false)
    }

    @Test("The user whose shop cannot be reached sees nothing changed and nothing reported")
    func aShopThatCannotBeReachedChangesNothing() async {
        let shop = shopWithProductOneInTheBag(catalog: [.stocked(id: 1, price: 12.99)])
        shop.cannotBeReached = true
        let user = User(shop: shop)
        let viewModel = user.bagScreen

        await viewModel.onAppear()
        viewModel.didDisappear()

        #expect(viewModel.hasChanges == false)
        #expect(viewModel.total == usd(9.99))
        #expect(shop.currentBag.total == usd(9.99))
    }

    @Test("The user who loses the shop part-way through a visit does not get back what it had said was sold out")
    func losingTheShopKeepsWhatWasKnown() async {
        let shop = makeShop(
            items: [oneJustAdded(1, price: 9.99), oneJustAdded(2, price: 5)],
            catalog: [.soldOut(id: 1), .stocked(id: 2, price: 5)]
        )
        let user = User(shop: shop)
        let viewModel = user.bagScreen
        await viewModel.onAppear()

        shop.cannotBeReached = true
        viewModel.didChangeQuantity(productId: pid(2), quantity: 2, in: inTheBag)
        await viewModel.inFlight?.value

        #expect(viewModel.rows.map(\.id) == [pid(2)])
        #expect(viewModel.rows.map(\.quantity) == [2])
    }

    @Test("The user reads on a row the one thing that changed, in words or in two amounts")
    func whatARowSays() async {
        let shop = makeShop(
            items: [
                bagItem(1, quantity: 1, price: 9.99, addedAt: Date(timeIntervalSince1970: 5)),
                bagItem(3, quantity: 4, price: 9.99, addedAt: Date(timeIntervalSince1970: 4)),
                bagItem(4, quantity: 3, price: 9.99, addedAt: Date(timeIntervalSince1970: 3)),
                bagItem(5, quantity: 1, price: 5, addedAt: Date(timeIntervalSince1970: 2)),
                bagItem(6, quantity: 1, price: 5, addedAt: Date(timeIntervalSince1970: 1))
            ],
            catalog: [
                .soldOut(id: 1),
                .fixture(id: 3, price: 9.99, category: "beauty", availability: .inStock(remaining: 2)),
                .fixture(id: 4, price: 9.99, category: "beauty", availability: .inStock(remaining: 1)),
                .stocked(id: 5, price: 8),
                .stocked(id: 6, price: 4)
            ]
        )
        let user = User(shop: shop)
        let viewModel = user.bagScreen

        await viewModel.onAppear()

        #expect(viewModel.changes.map(\.says) == [
            .soldOut("Sold out"),
            .howManyLeft("Only 2 left"),
            .howManyLeft("Only 1 left"),
            .priceMoved(BagChangeRow.PriceMove(was: usd(5).formatted(), now: usd(8).formatted(), isCheaper: false)),
            .priceMoved(BagChangeRow.PriceMove(was: usd(5).formatted(), now: usd(4).formatted(), isCheaper: true))
        ])
    }

    @Test("The user sees a line that is both dearer and short listed twice, once for each")
    func twoChangesToOneLine() async {
        let shop = makeShop(
            items: [bagItem(1, quantity: 5, price: 10, addedAt: Date())],
            catalog: [.fixture(id: 1, price: 12, category: "beauty", availability: .inStock(remaining: 2))]
        )
        let user = User(shop: shop)
        let viewModel = user.bagScreen

        await viewModel.onAppear()

        #expect(viewModel.changes.map(\.id) == [
            .priceWentUp(productId: pid(1), from: usd(10), to: usd(12)),
            .onlySomeLeft(productId: pid(1), available: 2)
        ])
        #expect(viewModel.rows.map(\.lineTotal) == [usd(24)])
    }

    @Test("The user is told which product every change is about, sold out or not")
    func changesAreNamed() async {
        let shop = makeShop(
            items: [oneJustAdded(1, price: 9.99), oneJustAdded(2, price: 5)],
            catalog: [.soldOut(id: 1), .stocked(id: 2, price: 8)]
        )
        let user = User(shop: shop)
        let viewModel = user.bagScreen

        await viewModel.onAppear()

        #expect(Set(viewModel.changes.compactMap(\.product?.title)) == ["Product 1", "Product 2"])
    }

    @Test("The user whose bag was emptied by the shop still sees why, rather than what looks like an empty bag")
    func emptiedByTheShopStillExplains() async {
        let shop = shopWithProductOneInTheBag(catalog: [.soldOut(id: 1)])
        let user = User(shop: shop)
        let viewModel = user.bagScreen

        await viewModel.onAppear()

        #expect(viewModel.isEmpty)
        #expect(viewModel.hasChanges)
    }

    @Test("The user who only looks keeps nothing: the bag is not written until they leave")
    func lookingKeepsNothing() async {
        let shop = shopWithProductOneInTheBag(catalog: [.stocked(id: 1, price: 12.99)])
        let user = User(shop: shop)
        let viewModel = user.bagScreen

        await viewModel.onAppear()

        #expect(viewModel.total == usd(12.99))
        #expect(shop.currentBag.total == usd(9.99))
    }

    @Test("The user sees the list of changes stay as it was when the screen appeared, while the bag is on screen")
    func theListDoesNotMoveWhileItIsRead() async {
        let shop = makeShop(
            items: [oneJustAdded(1, price: 9.99), oneJustAdded(2, price: 5)],
            catalog: [.stocked(id: 1, price: 12.99), .stocked(id: 2, price: 5)]
        )
        let user = User(shop: shop)
        let viewModel = user.bagScreen
        await viewModel.onAppear()
        let onArrival = viewModel.changes.map(\.says)

        shop.catalog = [.stocked(id: 1, price: 14.99), .stocked(id: 2, price: 6)]
        viewModel.didChangeQuantity(productId: pid(2), quantity: 2, in: inTheBag)
        await viewModel.inFlight?.value

        #expect(viewModel.changes.map(\.says) == onArrival)
        #expect(viewModel.changes.map(\.id) == [.priceWentUp(productId: pid(1), from: usd(9.99), to: usd(12.99))])
        #expect(viewModel.total == usd(26.99))
    }

    @Test("The user who takes a changed line out still sees its change listed")
    func aChangeOutlivesItsLine() async {
        let shop = shopWithProductOneInTheBag(catalog: [.stocked(id: 1, price: 12.99)])
        let user = User(shop: shop)
        let viewModel = user.bagScreen
        await viewModel.onAppear()

        viewModel.didSwipeToDelete(productId: pid(1), in: inTheBag)
        await viewModel.inFlight?.value

        #expect(viewModel.isEmpty)
        #expect(viewModel.changes.first?.product?.title == "Product 1")
    }

    @Test("The user who leaves the bag screen keeps the bag as they just saw it")
    func leavingKeepsTheBagAsSeen() async {
        let shop = makeShop(
            items: [bagItem(1, quantity: 5, price: 9.99, addedAt: Date()), oneJustAdded(2, price: 5), oneJustAdded(3, price: 1)],
            catalog: [
                .fixture(id: 1, price: 12.99, category: "beauty", availability: .inStock(remaining: 2)),
                .soldOut(id: 2)
            ]
        )
        let user = User(shop: shop)
        let viewModel = user.bagScreen
        await viewModel.onAppear()
        let seen = viewModel.bag

        viewModel.didDisappear()

        #expect(shop.currentBag == seen)
        #expect(shop.currentBag.items.map(\.id) == [pid(1)])
        #expect(shop.currentBag.total == usd(25.98))
    }

    @Test("The user who has seen a change does not see it the next time they open the bag")
    func aChangeIsShownOnce() async {
        let shop = shopWithProductOneInTheBag(catalog: [.stocked(id: 1, price: 12.99)])
        let user = User(shop: shop)
        let viewModel = user.bagScreen
        await viewModel.onAppear()
        #expect(viewModel.hasChanges)

        viewModel.didDisappear()
        #expect(viewModel.hasChanges == false)

        await viewModel.onAppear()

        #expect(viewModel.hasChanges == false)
        #expect(viewModel.total == usd(12.99))
    }

    @Test("The user is told on the next visit about something else that changed after this one, from the price last seen")
    func theNextChangeStartsFromWhatWasSeen() async {
        let shop = shopWithProductOneInTheBag(catalog: [.stocked(id: 1, price: 12.99)])
        let user = User(shop: shop)
        let viewModel = user.bagScreen
        await viewModel.onAppear()
        viewModel.didDisappear()

        shop.catalog = [.stocked(id: 1, price: 14.99)]
        await viewModel.onAppear()

        #expect(viewModel.changes.map(\.id) == [.priceWentUp(productId: pid(1), from: usd(12.99), to: usd(14.99))])
    }

    @Test("The user who opens the bag has not thereby changed it, or the screen would ask forever")
    func lookingDoesNotLoop() async {
        let shop = shopWithProductOneInTheBag(catalog: [.stocked(id: 1, price: 12.99)])
        let user = User(shop: shop)
        let viewModel = user.bagScreen

        await viewModel.onAppear()
        viewModel.didDisappear()
        await viewModel.inFlight?.value

        #expect(shop.lookups.count == 1)
    }

    @Test("The user who steps a line changes it as it is drawn, so it is kept at the price shown")
    func stepperWorksOnTheTruthfulLine() async {
        let shop = shopWithProductOneInTheBag(catalog: [.stocked(id: 1, price: 12.99)])
        let user = User(shop: shop)
        let viewModel = user.bagScreen
        await viewModel.onAppear()

        viewModel.didChangeQuantity(productId: pid(1), quantity: 3, in: inTheBag)
        await viewModel.inFlight?.value

        #expect(viewModel.rows.map(\.quantity) == [3])
        #expect(viewModel.total == usd(38.97))
        #expect(shop.currentBag.total == usd(38.97))
    }

    @Test("The user who asks for more than the shop has finds the line at what is left")
    func stepperCannotPassWhatIsLeft() async {
        let shop = makeShop(
            items: [bagItem(1, quantity: 2, price: 10, addedAt: Date())],
            catalog: [.fixture(id: 1, price: 10, category: "beauty", availability: .inStock(remaining: 2))]
        )
        let user = User(shop: shop)
        let viewModel = user.bagScreen
        await viewModel.onAppear()

        viewModel.didChangeQuantity(productId: pid(1), quantity: 3, in: inTheBag)
        await viewModel.inFlight?.value

        #expect(viewModel.rows.map(\.quantity) == [2])
        #expect(viewModel.total == usd(20))
    }

    @Test("The user who swipes away a line that was repriced takes it out of the kept bag")
    func swipeWorksOnTheTruthfulLine() async {
        let shop = makeShop(
            items: [oneJustAdded(1, price: 9.99), oneJustAdded(2, price: 5)],
            catalog: [.stocked(id: 1, price: 12.99), .stocked(id: 2, price: 5)]
        )
        let user = User(shop: shop)
        let viewModel = user.bagScreen
        await viewModel.onAppear()

        viewModel.didSwipeToDelete(productId: pid(1), in: inTheBag)
        await viewModel.inFlight?.value

        #expect(viewModel.rows.map(\.id) == [pid(2)])
        #expect(shop.currentBag.items.map(\.id) == [pid(2)])
    }

    @Test("The user hands the checkout the bag that is on screen: today's price, and nothing sold out")
    func theCheckoutIsHandedWhatIsShown() async {
        let shop = makeShop(
            items: [bagItem(1, quantity: 2, price: 9.99, addedAt: Date()), oneJustAdded(2, price: 5)],
            catalog: [.stocked(id: 1, price: 12.99), .soldOut(id: 2)]
        )
        let user = User(shop: shop)
        let viewModel = user.bagScreen

        await viewModel.onAppear()

        #expect(viewModel.bag.items.map(\.productId) == [pid(1)])
        #expect(viewModel.bag.items.map(\.lastKnownPrice) == [usd(12.99)])
        #expect(viewModel.bag.total == viewModel.total)
        #expect(Set(viewModel.products.keys) == [pid(1), pid(2)])
    }
}

private let inTheBag = TrackingContext.screen("bag")
