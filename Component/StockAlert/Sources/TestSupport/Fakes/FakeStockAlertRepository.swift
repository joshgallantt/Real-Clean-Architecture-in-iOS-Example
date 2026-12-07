import Broadcast
public import Product
public import StockAlert

@MainActor
public final class FakeStockAlertRepository: StockAlertRepository {
    private let broadcast: MainBroadcast<StockAlerts>

    public var whenItCannotKeep = false

    public init(stockAlerts: StockAlerts = StockAlerts()) {
        broadcast = MainBroadcast(stockAlerts)
    }

    public var stockAlerts: StockAlerts { broadcast.value }

    public func stockAlertsValues() -> AsyncStream<StockAlerts> { broadcast.values() }

    public func hasStockAlertValues(productId: ProductID) -> AsyncStream<Bool> {
        broadcast.values { $0.contains(productId: productId) }
    }

    public func save(_ stockAlerts: StockAlerts) async throws {
        await Task.yield()
        if whenItCannotKeep { throw CouldNotKeep() }
        broadcast.send(stockAlerts)
    }

    public struct CouldNotKeep: Error {}
}
