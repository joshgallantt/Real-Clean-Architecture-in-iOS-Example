import Foundation
import Testing
import Money

@Suite("Paying for a basket")
struct PayingForABasketTests {
    @Test("The user owes the exact total of everything in their basket")
    func totalOfABasket() {
        let user = User()

        user.takes(9.99)
        user.takes(49.99)

        #expect(user.amountDue == user.price(59.98))
    }

    @Test("The user who takes three of the same thing owes three times the price")
    func severalOfTheSameThing() {
        let user = User()

        user.takes(0.07, times: 3)

        #expect(user.amountDue == user.price(0.21))
    }

    @Test("The user with an empty basket owes nothing at all")
    func nothingInTheBasket() {
        let user = User()

        #expect(user.amountDue == nil)
    }

    @Test("The user is charged to the nearer penny for a price that falls between pennies")
    func roundingToWhatIsActuallyPaid() {
        let dearer = User()
        let cheaper = User()

        dearer.takes(Decimal(string: "9.995")!)
        cheaper.takes(Decimal(string: "9.994")!)

        #expect(dearer.amountDue == dearer.price(10.00))
        #expect(cheaper.amountDue == cheaper.price(9.99))
    }

    @Test("The user owes the same for two baskets reaching the same amount, however they got there")
    func sameAmountByAnotherRoute() {
        let inParts = User()
        let inOne = User()

        inParts.takes(0.10)
        inParts.takes(0.20)
        inOne.takes(0.30)

        #expect(inParts.amountDue == inOne.amountDue)
    }
}
