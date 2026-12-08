import Foundation
import Money
import MoneyTestSupport
import Order
import OrderData
import Product
import ProductTestSupport
import Session
import Testing

@Suite("Orders as they are kept on the device")
struct StoredOrdersTests {
    private let orders = Orders([
        Order(
            id: OrderID(rawValue: "A1B2"),
            lines: [OrderLine(productId: pid(1), quantity: 2, pricePaid: usd(9.99))],
            placedAt: Date(timeIntervalSinceReferenceDate: 100),
            paymentReference: PaymentReference(rawValue: "ref")
        )
    ])

    @Test("What is written is each order with its lines, priced in whole minor units")
    func writesTheShape() throws {
        let written = try StoredOrders(orders: orders).data()

        let object = try #require(try JSONSerialization.jsonObject(with: written) as? [NSDictionary])
        #expect(object == [[
            "id": "A1B2",
            "lines": [["productId": 1, "quantity": 2, "pricePaidMinorUnits": 999, "currencyCode": "USD"]],
            "placedAt": 100,
            "paymentReference": "ref"
        ]])
    }

    @Test("What is read back is what was written")
    func readsBackWhatItWrote() throws {
        #expect(try StoredOrders(data: StoredOrders(orders: orders).data()).orders == orders)
    }

    @Test("An order kept with no lines is passed over, and the rest are still read")
    func passesOverAnOrderWithNoLines() throws {
        let kept = Data("""
        [
          { "id": "EMPTY", "lines": [], "placedAt": 50, "paymentReference": "ref" },
          { "id": "A1B2", "lines": [{ "productId": 1, "quantity": 2, "pricePaidMinorUnits": 999, "currencyCode": "USD" }],
            "placedAt": 100, "paymentReference": "ref" }
        ]
        """.utf8)

        #expect(try StoredOrders(data: kept).orders == orders)
    }

    @Test("Orders are filed under their owner's id")
    func areFiledUnderTheirOwner() {
        #expect(OrdersKey(for: UserID(rawValue: 42)).name == "orders.42")
    }
}
