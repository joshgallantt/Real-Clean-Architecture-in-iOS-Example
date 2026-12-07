import Order
import OrderData
import Session

actor FakeReluctantOrderStore: OrderStore {
    struct Refused: Error {}

    private struct Waiter {
        let owner: UserID?
        let orders: Orders
        let kept: CheckedContinuation<Void, Never>
    }

    private var refusalsLeft: Int
    private var kept: [UserID?: Orders] = [:]
    private var waiting: [Waiter] = []
    private let store: OrderStore

    init(refusing refusals: Int, over store: OrderStore) {
        self.refusalsLeft = refusals
        self.store = store
    }

    nonisolated func getOrders(for owner: UserID?) -> Orders {
        store.getOrders(for: owner)
    }

    func setOrders(_ orders: Orders, for owner: UserID?) async throws {
        let refuses = refusalsLeft > 0
        refusalsLeft = max(0, refusalsLeft - 1)
        if refuses { throw Refused() }
        try await store.setOrders(orders, for: owner)

        kept[owner] = orders
        let answered = waiting.filter { $0.owner == owner && $0.orders == orders }
        waiting.removeAll { $0.owner == owner && $0.orders == orders }
        answered.forEach { $0.kept.resume() }
    }

    func untilKept(_ orders: Orders, for owner: UserID?) async {
        if kept[owner] == orders || store.getOrders(for: owner) == orders { return }
        await withCheckedContinuation { (kept: CheckedContinuation<Void, Never>) in
            waiting.append(Waiter(owner: owner, orders: orders, kept: kept))
        }
    }
}
