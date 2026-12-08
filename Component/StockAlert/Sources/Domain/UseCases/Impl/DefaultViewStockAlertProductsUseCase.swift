public import Product

public struct DefaultViewStockAlertProductsUseCase: ViewStockAlertProductsUseCase {
    private let repository: StockAlertRepository
    private let lookUpProducts: LookUpProductsUseCase

    public init(repository: StockAlertRepository, lookUpProducts: LookUpProductsUseCase) {
        self.repository = repository
        self.lookUpProducts = lookUpProducts
    }

    @MainActor
    public func callAsFunction() async -> Result<[Product], ProductError> {
        let alertedOn = repository.stockAlerts.items.map(\.productId)
        guard !alertedOn.isEmpty else { return .success([]) }

        guard case .success(let products) = await lookUpProducts(ids: alertedOn) else {
            return .failure(.unavailable)
        }

        return .success(
            products.filter(\.availability.isAvailable) + products.filter { !$0.availability.isAvailable }
        )
    }
}
