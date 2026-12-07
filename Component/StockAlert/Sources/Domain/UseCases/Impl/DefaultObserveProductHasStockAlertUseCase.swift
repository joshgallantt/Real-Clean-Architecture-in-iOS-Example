public import Product

public struct DefaultObserveProductHasStockAlertUseCase: ObserveProductHasStockAlertUseCase {
    private let repository: StockAlertRepository

    public init(repository: StockAlertRepository) {
        self.repository = repository
    }

    @MainActor
    public func callAsFunction(productId: ProductID) -> AsyncStream<Bool> {
        repository.hasStockAlertValues(productId: productId)
    }
}
