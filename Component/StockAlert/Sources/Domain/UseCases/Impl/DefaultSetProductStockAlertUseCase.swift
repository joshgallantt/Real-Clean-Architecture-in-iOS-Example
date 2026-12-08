public import Product
public import Session

public struct DefaultSetProductStockAlertUseCase: SetProductStockAlertUseCase {
    private let repository: StockAlertRepository
    private let getSession: GetSessionUseCase

    public init(repository: StockAlertRepository, getSession: GetSessionUseCase) {
        self.repository = repository
        self.getSession = getSession
    }

    @MainActor
    @discardableResult
    public func callAsFunction(
        productId: ProductID,
        isOn: Bool
    ) async -> Result<Void, StockAlertError> {
        guard getSession().isLoggedIn else {
            return .failure(.unauthenticated)
        }

        let stockAlerts = repository.stockAlerts
        let updated = isOn
            ? stockAlerts.adding(StockAlert(productId: productId))
            : stockAlerts.removing(productId: productId)

        guard updated != stockAlerts else { return .success(()) }

        do {
            try repository.save(updated)
            return .success(())
        } catch {
            return .failure(.unavailable)
        }
    }
}
