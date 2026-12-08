import Foundation
import ProductTestSupport
import Testing
import Product
import StockAlert

@MainActor
@Suite("What a shopper with stock alerts is shown")
struct WhatAShopperIsShownTests {
    @Test("The user is shown something still sold out, as still sold out")
    func stillSoldOut() async {
        let user = User(signedInAs: 1)
        await user.setAlert(productId: 1)
        await user.setAlert(productId: 2)

        user.theShopSells(soldOut(1), inStock(2))

        #expect(await user.shownAsSoldOut() == [pid(1)])
    }

    @Test("The user is shown something the shop has again as back, from the very same alerts")
    func back() async {
        let user = User(signedInAs: 1)
        await user.setAlert(productId: 1)
        await user.setAlert(productId: 2)

        user.theShopSells(soldOut(1), inStock(2))

        #expect(await user.shownAsBack() == [pid(2)])
    }

    @Test("The user is shown every alerted product the shop still sells exactly once")
    func everythingOnce() async {
        let user = User(signedInAs: 1)
        for id in 1...4 { await user.setAlert(productId: id) }

        user.theShopSells(soldOut(1), inStock(2), soldOut(3), inStock(4))

        let shown = await user.shown()
        #expect(shown.count == 4)
        #expect(Set(shown) == [pid(1), pid(2), pid(3), pid(4)])
        #expect(Set(await user.shownAsSoldOut()).isDisjoint(with: Set(await user.shownAsBack())))
    }

    @Test("The user is shown what has come back first, then what is still sold out, each in the shop's order")
    func backComesFirst() async {
        let user = User(signedInAs: 1)
        for id in 1...4 { await user.setAlert(productId: id) }

        user.theShopSells(soldOut(1), inStock(2), soldOut(3), inStock(4))

        #expect(await user.shown() == [pid(2), pid(4), pid(1), pid(3)])
    }

    @Test("The user is not shown an alert for something the shop has stopped selling")
    func stoppedSelling() async {
        let user = User(signedInAs: 1)
        await user.setAlert(productId: 1)

        user.theShopSells()

        #expect(await user.shown() == [])
    }

    @Test("The user with no alerts is shown nothing")
    func noAlerts() async {
        let user = User(signedInAs: 1)

        #expect(await user.shown() == [])
    }

    @Test("The user whose alerts cannot be looked up in the shop gets that as an answer of its own, not an empty list")
    func theShopCannotBeReached() async {
        let user = User(signedInAs: 1)
        await user.setAlert(productId: 1)

        user.shop.cannotBeReached = true

        #expect(await user.alertedProducts() == .failure(.unavailable))
    }
}
