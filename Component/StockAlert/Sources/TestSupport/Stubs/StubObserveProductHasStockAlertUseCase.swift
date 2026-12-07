import Broadcast
public import Product
public import StockAlert

@MainActor
public final class StubObserveProductHasStockAlertUseCase: ObserveProductHasStockAlertUseCase {
    private let broadcast: MainBroadcast<Bool>

    public init(_ isOn: Bool = false) {
        broadcast = MainBroadcast(isOn)
    }

    public var isOn: Bool { broadcast.value }

    public func send(_ isOn: Bool) { broadcast.send(isOn) }

    public func callAsFunction(productId: ProductID) -> AsyncStream<Bool> { broadcast.values() }
}
