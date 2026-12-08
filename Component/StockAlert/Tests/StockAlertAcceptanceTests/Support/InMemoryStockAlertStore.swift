import Session
import StockAlert
import StockAlertData

@MainActor
final class InMemoryStockAlertStore: StockAlertStore {
    private var kept: [UserID: [StockAlert]] = [:]

    func getItems(for owner: UserID?) -> [StockAlert] {
        guard let owner, let items = kept[owner] else { return [] }
        return items
    }

    func setItems(_ items: [StockAlert], for owner: UserID?) {
        guard let owner else { return }
        kept[owner] = items
    }
}
