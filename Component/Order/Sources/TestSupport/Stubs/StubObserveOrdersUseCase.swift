import Broadcast
public import Order

@MainActor
public final class StubObserveOrdersUseCase: ObserveOrdersUseCase {
    private let broadcast: MainBroadcast<Orders>

    public init(_ orders: Orders = Orders()) {
        broadcast = MainBroadcast(orders)
    }

    public func callAsFunction() -> AsyncStream<Orders> { broadcast.values() }

    public func send(_ orders: Orders) { broadcast.send(orders) }
}
