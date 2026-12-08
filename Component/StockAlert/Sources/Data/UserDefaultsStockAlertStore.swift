import Foundation
import OSLog
public import Session
public import StockAlert

public struct UserDefaultsStockAlertStore: StockAlertStore {
    private let log = Logger(subsystem: "StockAlert", category: "Store")

    public init() {}

    public func getItems(for owner: UserID?) -> [StockAlert] {
        guard let owner, let data = UserDefaults.standard.data(forKey: StockAlertKey(for: owner).name) else { return [] }
        do {
            return try StoredStockAlerts(data: data).items
        } catch {
            log.fault("The stock alerts on this device could not be read: \(String(describing: error), privacy: .public)")
            return []
        }
    }

    public func setItems(_ items: [StockAlert], for owner: UserID?) throws {
        guard let owner else { return }
        UserDefaults.standard.set(try StoredStockAlerts(items: items).data(), forKey: StockAlertKey(for: owner).name)
    }
}
