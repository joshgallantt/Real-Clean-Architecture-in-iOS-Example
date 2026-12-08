public import Product
public import StockAlert

@MainActor
public final class SpyViewStockAlertProductsUseCase: ViewStockAlertProductsUseCase {
    public init() {}

    public var result: Result<[Product], ProductError> = .success([])
    public private(set) var callCount = 0

    public func callAsFunction() async -> Result<[Product], ProductError> {
        callCount += 1
        return result
    }
}
