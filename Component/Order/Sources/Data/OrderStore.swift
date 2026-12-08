public import Order
public import Session

@MainActor
public protocol OrderStore {
    func getOrders(for owner: UserID?) -> Orders
    func setOrders(_ orders: Orders, for owner: UserID?) throws
}
