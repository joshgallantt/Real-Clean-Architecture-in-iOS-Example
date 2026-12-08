import Foundation
public import Product
public import Session

public struct DefaultSetProductStockAlertUseCase: SetProductStockAlertUseCase {
    private let repository: StockAlertRepository
    private let checkSession: CheckSessionUseCase

    public init(repository: StockAlertRepository, checkSession: CheckSessionUseCase) {
        self.repository = repository
        self.checkSession = checkSession
    }

    @MainActor
    @discardableResult
    public func callAsFunction(
        productId: ProductID,
        isOn: Bool
    ) async -> Result<Void, StockAlertError> {
        guard checkSession().isLoggedIn else {
            return .failure(.unauthenticated)
        }

        let stockAlerts = repository.stockAlerts
        let updated = isOn
            ? stockAlerts.adding(StockAlert(productId: productId, dateAdded: Date()))
            : stockAlerts.removing(productId: productId)

        guard updated != stockAlerts else { return .success(()) }

        repository.save(updated)
        return .success(())
    }
}
