import Order
import OrderData
import Session

@MainActor
final class InMemoryOrderStore: OrderStore {
    private var kept: [UserID: Orders] = [:]

    func getOrders(for owner: UserID?) -> Orders {
        guard let owner, let orders = kept[owner] else { return Orders([]) }
        return orders
    }

    func setOrders(_ orders: Orders, for owner: UserID?) {
        guard let owner else { return }
        kept[owner] = orders
    }
}
