import Broadcast
import Foundation
public import Product
public import Session
public import StockAlert
public import StockAlertData

public struct StockAlertDI {
    public let observeStockAlertsUseCase: ObserveStockAlertsUseCase
    public let observeProductHasStockAlertUseCase: ObserveProductHasStockAlertUseCase
    public let setProductStockAlertUseCase: SetProductStockAlertUseCase
    public let viewStockAlertProductsUseCase: ViewStockAlertProductsUseCase

    @MainActor
    public init(
        checkSession: CheckSessionUseCase,
        observeSession: ObserveSessionUseCase,
        lookUpProducts: LookUpProductsUseCase,
        store: StockAlertStore
    ) {
        let repository = DefaultStockAlertRepository(
            store: store,
            owner: { Self.owner(for: checkSession()) },
            ownerValues: observeSession().distinct(Self.owner(for:))
        )

        self.observeStockAlertsUseCase = DefaultObserveStockAlertsUseCase(repository: repository)
        self.observeProductHasStockAlertUseCase = DefaultObserveProductHasStockAlertUseCase(repository: repository)
        self.setProductStockAlertUseCase = DefaultSetProductStockAlertUseCase(
            repository: repository,
            checkSession: checkSession
        )
        self.viewStockAlertProductsUseCase = DefaultViewStockAlertProductsUseCase(
            repository: repository,
            lookUpProducts: lookUpProducts
        )
    }

    private static func owner(for session: Session) -> UserID? {
        switch session {
        case .guest:
            nil
        case .authenticated(let user):
            user.id
        }
    }
}
