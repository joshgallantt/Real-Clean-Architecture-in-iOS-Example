import Order
import OrderData
import Session
import Synchronization

final class FakeReluctantOrderStore: OrderStore {
    struct Refused: Error {}

    private let refusalsLeft: Mutex<Int>
    private let store: OrderStore

    init(refusing refusals: Int, over store: OrderStore) {
        self.refusalsLeft = Mutex(refusals)
        self.store = store
    }

    func getOrders(for owner: UserID?) -> Orders {
        store.getOrders(for: owner)
    }

    func setOrders(_ orders: Orders, for owner: UserID?) async throws {
        let refuses = refusalsLeft.withLock { left in
            defer { left = max(0, left - 1) }
            return left > 0
        }
        if refuses { throw Refused() }
        try await store.setOrders(orders, for: owner)
    }
}
