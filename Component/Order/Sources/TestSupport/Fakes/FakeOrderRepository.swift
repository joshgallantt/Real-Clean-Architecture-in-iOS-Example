import Broadcast
public import Order

@MainActor
public final class FakeOrderRepository: OrderRepository {
    private let broadcast = MainBroadcast(Orders([]))

    public init() {}

    public var orders: Orders { broadcast.value }

    public func ordersValues() -> AsyncStream<Orders> { broadcast.values() }

    public func save(_ order: Order) {
        broadcast.send(broadcast.value.adding(order))
    }
}
