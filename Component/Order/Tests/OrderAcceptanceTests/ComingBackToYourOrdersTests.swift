import MoneyTestSupport
import Foundation
import Testing
import Money
import Order

@MainActor
@Suite("Coming back to what you bought")
struct ComingBackToYourOrdersTests {
    @Test("The user still has an order after closing the app and opening it again")
    func ordersSurviveLeaving() async {
        let user = User()
        await user.buy(item(1, quantity: 2, at: 9.99))

        let returning = await user.leaveAndComeBack()

        #expect(returning.orders.count == 1)
        #expect(returning.orders.mostRecent?.total == usd(19.98))
        #expect(returning.orders.mostRecent?.lines.first?.quantity == 2)
    }

    @Test("The user comes back to an order worth exactly what it was worth when it was placed")
    func totalsSurviveExactly() async {
        let user = User()
        await user.buy(item(1, quantity: 3, at: 0.10), item(2, at: 19.99))

        let returning = await user.leaveAndComeBack()

        #expect(returning.orders.mostRecent?.total == usd(20.29))
    }

    @Test("The user owns the orders they placed, and another user sees none of them")
    func ordersAreOwned() async {
        let user = User(signedInAs: 1)
        await user.buy(item(1, at: 9.99))
        await user.writesToSettle()

        await user.signOut()
        #expect(user.orders.isEmpty)

        await user.signIn(asUserId: 2)
        #expect(user.orders.isEmpty)
    }

    @Test("The user who signs back in gets their own orders back")
    func signingBackInRestoresThem() async {
        let user = User(signedInAs: 1)
        await user.buy(item(1, at: 9.99))
        await user.writesToSettle()

        await user.signOut()
        await user.signIn(asUserId: 1)

        #expect(user.orders.count == 1)
        #expect(user.orders.mostRecent?.total == usd(9.99))
    }

    @Test("The user who has bought nothing has no orders to look at")
    func nothingBought() async {
        let user = await User().opensTheApp()

        #expect(user.orders.isEmpty)
        #expect(user.orders.mostRecent == nil)
    }

    @Test("The user keeps an order that could not be written at first, once the disk allows it")
    func aFailedWriteIsTriedAgain() async {
        let user = User(theDiskRefusesTheFirst: 2)

        await user.buy(item(1, at: 9.99))
        let returning = await user.leaveAndComeBack()

        #expect(returning.orders.count == 1)
    }

    @Test("The user whose orders cannot be written to disk is not left with a write that kept quiet")
    func aFailedWriteIsReported() async {
        #expect(await aDiskThatCannotBeWrittenToSaysSo())
    }
}
