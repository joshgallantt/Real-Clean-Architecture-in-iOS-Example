import Foundation
import Testing
import Product
import Session
import StockAlert
import StockAlertData

@Suite("Stock alerts as they are kept on the device")
struct StoredStockAlertsTests {
    private let kept = Data(#"[{"id":7,"dateAdded":773020800},{"id":3,"dateAdded":773020860}]"#.utf8)

    private let asked = [
        StockAlert(productId: ProductID(rawValue: 7), dateAdded: Date(timeIntervalSinceReferenceDate: 773_020_800)),
        StockAlert(productId: ProductID(rawValue: 3), dateAdded: Date(timeIntervalSinceReferenceDate: 773_020_860))
    ]

    @Test("What was kept is read back as the alerts that were asked for")
    func readsWhatWasKept() throws {
        #expect(try StoredStockAlerts(data: kept).items == asked)
    }

    @Test("Alerts are filed under their owner's id")
    func areFiledUnderTheirOwner() {
        #expect(StockAlertKey(for: UserID(rawValue: 42)).name == "stockAlerts.42")
    }

    @Test("What is written is a list of product ids and the dates they were asked about")
    func writesTheShape() throws {
        let written = try StoredStockAlerts(items: asked).data()

        let object = try #require(try JSONSerialization.jsonObject(with: written) as? [[String: Double]])
        #expect(object == [["id": 7, "dateAdded": 773_020_800], ["id": 3, "dateAdded": 773_020_860]])
    }
}
