public import Product

public protocol ObserveProductHasStockAlertUseCase: Sendable {
    @MainActor
    func callAsFunction(productId: ProductID) -> AsyncStream<Bool>
}

public protocol ObserveStockAlertsUseCase: Sendable {
    @MainActor
    func callAsFunction() -> AsyncStream<StockAlerts>
}

public protocol SetProductStockAlertUseCase: Sendable {
    @discardableResult
    func callAsFunction(productId: ProductID, isOn: Bool) async -> Result<Void, StockAlertError>
}

public protocol GetStockAlertProductsUseCase: Sendable {
    func callAsFunction() async -> Result<[Product], StockAlertError>
}
