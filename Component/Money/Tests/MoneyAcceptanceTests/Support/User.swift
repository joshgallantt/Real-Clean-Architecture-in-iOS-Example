import Foundation
import Money

final class User {
    private let currency = Currency.usd
    private var taken: [Money] = []

    func takes(_ price: Decimal) {
        takes(price, times: 1)
    }

    func takes(_ price: Decimal, times count: Int) {
        taken.append(Money(amount: price, currency: currency) * count)
    }

    var amountDue: Money? {
        Money.total(of: taken)
    }

    func price(_ amount: Decimal) -> Money {
        Money(amount: amount, currency: currency)
    }
}
