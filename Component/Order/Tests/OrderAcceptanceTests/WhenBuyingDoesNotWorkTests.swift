import MoneyTestSupport
import Foundation
import Testing
import Money
import Order
import OrderData

@MainActor
@Suite("When buying does not work")
struct WhenBuyingDoesNotWorkTests {
    @Test("The user who is a guest is asked to sign in rather than sold anything")
    func guestsCannotBuy() async {
        let user = User(signedInAs: nil)

        let result = await user.buy(item(1, quantity: 1, at: 9.99))

        #expect(result == .failure(.unauthenticated))
        #expect(user.orders.isEmpty)
    }

    @Test("The user whose payment is declined is left with no order")
    func declinedLeavesNoOrder() async {
        let user = User(theShopTakesPayment: .declines)

        let result = await user.buy(item(1, quantity: 1, at: 9.99))

        #expect(result == .failure(.paymentDeclined))
        #expect(user.orders.isEmpty)
    }

    @Test("The user is told a processor that cannot be reached apart from a decline")
    func unavailableIsNotADecline() async {
        let user = User(theShopTakesPayment: .unavailable)

        let result = await user.buy(item(1, quantity: 1, at: 9.99))

        #expect(result == .failure(.unavailable))
        #expect(user.orders.isEmpty)
    }

    @Test("The user who signs in after being turned away can then buy")
    func signingInThenBuying() async {
        let user = User(signedInAs: nil)
        #expect(await user.buy(item(1, quantity: 1, at: 9.99)) == .failure(.unauthenticated))

        await user.signIn(asUserId: 7)

        #expect((try? await user.buy(item(1, quantity: 1, at: 9.99)).get())?.total == usd(9.99))
    }
}
