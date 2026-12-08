import Broadcast
public import Order
public import Session

@MainActor
public final class DefaultOrderRepository: OrderRepository {
    private let store: OrderStore
    private let orders: MainBroadcast<Orders>
    private let currentOwner: @MainActor () -> UserID?
    private var owner: UserID?

    public init(
        store: OrderStore,
        owner: @escaping @MainActor () -> UserID?,
        ownerValues: AsyncStream<UserID?>
    ) {
        let present = owner()
        self.store = store
        self.currentOwner = owner
        self.owner = present
        self.orders = MainBroadcast(store.getOrders(for: present))

        Task { [weak self] in
            for await _ in ownerValues {
                self?.followOwner()
            }
        }
    }

    public func ordersValues() -> AsyncStream<Orders> {
        followOwner()
        return orders.values()
    }

    public func save(_ order: Order) {
        followOwner()
        let orders = orders.value.adding(order)
        self.orders.send(orders)
        store.setOrders(orders, for: owner)
    }

    private func followOwner() {
        let present = currentOwner()
        guard present != owner else { return }
        owner = present
        orders.send(store.getOrders(for: present))
    }
}
