import Broadcast
public import StockAlert

@MainActor
public final class StubObserveStockAlertsUseCase: ObserveStockAlertsUseCase {
    private let broadcast = MainBroadcast(StockAlerts(items: []))

    public init() {}

    public func send(_ stockAlerts: StockAlerts) { broadcast.send(stockAlerts) }

    public func callAsFunction() -> AsyncStream<StockAlerts> { broadcast.values() }
}
