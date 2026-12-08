import Bag
import BagData
import Foundation
import Money
import MoneyTestSupport
import Product
import ProductTestSupport
import Session
import Testing

@Suite("A bag as it is kept on the device")
struct StoredBagTests {
    private let bag = Bag(items: [
        BagItem(
            productId: pid(1),
            quantity: 2,
            lastKnownPrice: usd(9.99),
            dateAdded: Date(timeIntervalSinceReferenceDate: 100)
        )
    ])

    @Test("What is written is each line with its price in whole minor units, under items")
    func writesTheShape() throws {
        let written = try StoredBag(bag: bag).data()

        let object = try #require(try JSONSerialization.jsonObject(with: written) as? NSDictionary)
        #expect(object == ["items": [[
            "productId": 1,
            "quantity": 2,
            "lastKnownPriceMinorUnits": 999,
            "currencyCode": "USD",
            "dateAdded": 100
        ]]])
    }

    @Test("What is read back is what was written")
    func readsBackWhatItWrote() throws {
        #expect(try StoredBag(data: StoredBag(bag: bag).data()).bag == bag)
    }

    @Test("A guest's bag is filed apart from a signed-in shopper's, each under their own name")
    func isFiledByWhoItBelongsTo() {
        let session = Session.authenticated(
            .init(id: UserID(rawValue: 42), email: Email("ada@example.com"), name: PersonName(first: "Ada", last: nil))
        )

        #expect(BagKey(for: .guest).name == "bag.guest")
        #expect(BagKey(for: session).name == "bag.42")
    }
}
