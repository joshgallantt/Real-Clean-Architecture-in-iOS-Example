import Order
import OrderData
import Session

@MainActor
final class FakeReluctantOrderStore: OrderStore {
    struct Refused: Error {}

    private struct Waiter {
        let owner: UserID?
        let orders: Orders
        let kept: CheckedContinuation<Void, Never>
    }

    private var refusalsLeft: Int
    private var kept: [UserID: Orders] = [:]
    private var waiting: [Waiter] = []

    init(refusing refusals: Int) {
        self.refusalsLeft = refusals
    }

    func getOrders(for owner: UserID?) -> Orders {
        guard let owner, let orders = kept[owner] else { return Orders() }
        return orders
    }

    func setOrders(_ orders: Orders, for owner: UserID?) throws {
        let refuses = refusalsLeft > 0
        refusalsLeft = max(0, refusalsLeft - 1)
        if refuses { throw Refused() }
        guard let owner else { return }

        kept[owner] = orders
        let answered = waiting.filter { $0.owner == owner && $0.orders == orders }
        waiting.removeAll { $0.owner == owner && $0.orders == orders }
        answered.forEach { $0.kept.resume() }
    }

    func untilKept(_ orders: Orders, for owner: UserID?) async {
        if getOrders(for: owner) == orders { return }
        await withCheckedContinuation { (kept: CheckedContinuation<Void, Never>) in
            waiting.append(Waiter(owner: owner, orders: orders, kept: kept))
        }
    }
}
