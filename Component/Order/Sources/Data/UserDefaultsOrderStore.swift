import Foundation
import OSLog
public import Order
public import Session

public struct UserDefaultsOrderStore: OrderStore {
    private let log = Logger(subsystem: "Orders", category: "Store")

    public init() {}

    public func getOrders(for owner: UserID?) -> Orders {
        guard let owner, let data = UserDefaults.standard.data(forKey: OrdersKey(for: owner).name) else { return Orders([]) }
        do {
            return try StoredOrders(data: data).orders
        } catch {
            log.fault("The orders on this device could not be read: \(String(describing: error), privacy: .public)")
            return Orders([])
        }
    }

    public func setOrders(_ orders: Orders, for owner: UserID?) {
        guard let owner else { return }
        do {
            UserDefaults.standard.set(try StoredOrders(orders: orders).data(), forKey: OrdersKey(for: owner).name)
        } catch {
            log.fault("The orders could not be kept on this device: \(String(describing: error), privacy: .public)")
        }
    }
}
