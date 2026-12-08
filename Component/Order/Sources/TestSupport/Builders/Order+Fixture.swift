import Money
import MoneyTestSupport
public import Order
import Product
import ProductTestSupport
import Foundation

extension Order {
    public static func fixture() -> Order {
        Order(
            id: OrderID(),
            lines: [OrderLine(productId: pid(1), quantity: 1, pricePaid: usd(9.99))],
            placedAt: Date(),
            paymentReference: PaymentReference(rawValue: "ref")
        )
    }
}
