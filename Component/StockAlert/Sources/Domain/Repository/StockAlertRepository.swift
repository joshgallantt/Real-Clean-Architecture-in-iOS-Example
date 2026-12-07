public import Product

public protocol StockAlertRepository: Sendable {
    @MainActor
    var stockAlerts: StockAlerts { get }

    @MainActor
    func stockAlertsValues() -> AsyncStream<StockAlerts>

    @MainActor
    func hasStockAlertValues(productId: ProductID) -> AsyncStream<Bool>

    @MainActor
    func save(_ stockAlerts: StockAlerts) async throws
}
