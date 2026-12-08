public import Session
public import StockAlert

@MainActor
public protocol StockAlertStore {
    func getItems(for owner: UserID?) -> [StockAlert]
    func setItems(_ items: [StockAlert], for owner: UserID?) throws
}
