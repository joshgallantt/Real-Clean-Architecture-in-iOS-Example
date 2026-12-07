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
    public let getStockAlertProductsUseCase: GetStockAlertProductsUseCase

    @MainActor
    public init(
        getSession: GetSessionUseCase,
        observeSession: ObserveSessionUseCase,
        lookUpProducts: LookUpProductsUseCase,
        store: StockAlertStore
    ) {
        let repository = DefaultStockAlertRepository(
            store: store,
            owner: { Self.owner(for: getSession()) },
            ownerValues: observeSession().distinct(Self.owner(for:))
        )

        self.observeStockAlertsUseCase = DefaultObserveStockAlertsUseCase(repository: repository)
        self.observeProductHasStockAlertUseCase = DefaultObserveProductHasStockAlertUseCase(repository: repository)
        self.setProductStockAlertUseCase = DefaultSetProductStockAlertUseCase(
            repository: repository,
            getSession: getSession
        )
        self.getStockAlertProductsUseCase = DefaultGetStockAlertProductsUseCase(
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
