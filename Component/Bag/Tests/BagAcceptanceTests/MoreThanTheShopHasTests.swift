import MoneyTestSupport
import Foundation
import ProductTestSupport
import Testing
import Bag
import Money
import Product

@MainActor
@Suite("Asking for more than the shop has")
struct MoreThanTheShopHasTests {
    @Test("The user is told when a line comes down to what the shop can actually supply")
    func quantityIsCapped() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 10)
        await user.changeQuantity(ofProductId: 1, to: 5)

        user.theShopNowSells(shopSells(1, at: 10, remaining: 2))
        await user.looks()

        #expect(user.shown.bag.quantity(of: pid(1)) == 2)
        #expect(user.shown.bag.total == usd(20))
        #expect(user.shown.changes == [.onlySomeLeft(productId: pid(1), available: 2)])
    }

    @Test("The user who asks for exactly what the shop has is not told of a shortage")
    func exactlyEnough() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 10)
        await user.changeQuantity(ofProductId: 1, to: 2)

        user.theShopNowSells(shopSells(1, at: 10, remaining: 2))
        await user.looks()

        #expect(user.shown.bag.quantity(of: pid(1)) == 2)
        #expect(user.shown.changes.isEmpty)
    }

    @Test("The user is told both when a line is both short and repriced, because they are two facts")
    func shortAndRepriced() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 10)
        await user.changeQuantity(ofProductId: 1, to: 5)

        user.theShopNowSells(shopSells(1, at: 12, remaining: 2))
        await user.looks()

        #expect(user.shown.changes == [
            .priceWentUp(productId: pid(1), from: usd(10), to: usd(12)),
            .onlySomeLeft(productId: pid(1), available: 2)
        ])
        #expect(user.shown.bag.total == usd(24))
    }

    @Test("The user who saw the shortage and still wants more is cut again, and told again")
    func askingForMoreAgain() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 10)
        await user.changeQuantity(ofProductId: 1, to: 5)
        user.theShopNowSells(shopSells(1, at: 10, remaining: 2))
        await user.visits()

        await user.changeQuantity(ofProductId: 1, to: 4)
        await user.looks()

        #expect(user.shown.bag.quantity(of: pid(1)) == 2)
        #expect(user.shown.changes == [.onlySomeLeft(productId: pid(1), available: 2)])
    }
}
