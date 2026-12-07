import Broadcast
import Foundation
import OSLog
public import Order
public import Session

@MainActor
public final class DefaultOrderRepository: OrderRepository {
    private let store: OrderStore
    private let orders: MainBroadcast<Orders>
    private let currentOwner: @MainActor () -> UserID?
    private var owner: UserID?
    private var pendingWrite: Task<Void, Never>?
    private let retryAfter: [Duration]
    private let log = Logger(subsystem: "Orders", category: "Store")

    public init(
        store: OrderStore,
        owner: @escaping @MainActor () -> UserID?,
        ownerValues: AsyncStream<UserID?>,
        retryAfter: [Duration]
    ) {
        let present = owner()
        self.store = store
        self.retryAfter = retryAfter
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

        let store = store
        let owner = owner
        let previous = pendingWrite
        let waits = [.zero] + retryAfter
        let log = log
        pendingWrite = Task {
            await previous?.value
            for wait in waits {
                try? await Task.sleep(for: wait)
                do {
                    try await store.setOrders(orders, for: owner)
                    return
                } catch {
                    continue
                }
            }
            log.fault("Orders could not be written to this device after \(waits.count) tries")
        }
    }

    private func followOwner() {
        let present = currentOwner()
        guard present != owner else { return }
        owner = present
        orders.send(store.getOrders(for: present))
    }
}
