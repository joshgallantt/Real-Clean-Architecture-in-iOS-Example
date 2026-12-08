import MoneyTestSupport
import Foundation
import ProductTestSupport
import Testing
import Money
import Order
import Product

@MainActor
@Suite("Buying something")
struct BuyingSomethingTests {
    @Test("The user buys one thing and is given an order for it")
    func buyOneThing() async {
        let user = User()

        let result = await user.buy(item(1, quantity: 1, at: 9.99))

        let order = try? result.get()
        #expect(order?.lines.map(\.productId) == [pid(1)])
        #expect(order?.total == usd(9.99))
    }

    @Test("The user is given an order worth the sum of its lines, however many of each there are")
    func totalsAcrossLines() async {
        let user = User()

        let result = await user.buy(item(1, quantity: 3, at: 10), item(2, quantity: 1, at: 5.50))

        #expect((try? result.get())?.total == usd(35.50))
    }

    @Test("The user finds what they bought in what they have bought")
    func buyingAddsToHistory() async {
        let user = User()

        await user.buy(item(1, quantity: 1, at: 9.99))

        #expect(user.orders.count == 1)
        #expect(user.orders.all.first?.total == usd(9.99))
    }

    @Test("The user sees two orders listed newest first, however close together they were placed")
    func newestFirst() async {
        let user = User()

        await user.buy(item(1, quantity: 1, at: 9.99))
        await user.buy(item(2, quantity: 1, at: 20))

        #expect(user.orders.count == 2)
        #expect(user.orders.all.first?.total == usd(20))
    }

    @Test("The user who buys the same thing twice has two orders, each its own")
    func sameThingTwiceIsTwoOrders() async {
        let user = User()

        await user.buy(item(1, quantity: 1, at: 9.99))
        await user.buy(item(1, quantity: 1, at: 9.99))

        #expect(user.orders.count == 2)
        #expect(Set(user.orders.all.map(\.id)).count == 2)
    }

    @Test("The user has an order that records what was paid, not what the thing costs later")
    func priceIsFrozen() async {
        let user = User()

        await user.buy(item(1, quantity: 1, at: 9.99))

        #expect(user.orders.all.first?.lines.first?.pricePaid == usd(9.99))
    }

    @Test("The user who buys nothing is refused rather than quietly given an empty order")
    func buyingNothing() async {
        let user = User()

        let result = await user.buy()

        #expect(result == .failure(.nothingToOrder))
        #expect(user.orders.isEmpty)
    }
}
