import Broadcast
public import Order
public import OrderData
public import Session

public struct OrderDI {
    private let repository: OrderRepository

    public let placeOrderUseCase: PlaceOrderUseCase
    public let observeOrdersUseCase: ObserveOrdersUseCase

    @MainActor
    public init(
        checkSession: CheckSessionUseCase,
        observeSession: ObserveSessionUseCase,
        store: OrderStore,
        payment: PaymentService
    ) {
        let repository = DefaultOrderRepository(
            store: store,
            owner: { Self.owner(for: checkSession()) },
            ownerValues: observeSession().distinct(Self.owner(for:))
        )
        self.repository = repository

        self.placeOrderUseCase = DefaultPlaceOrderUseCase(
            repository: repository,
            payment: payment,
            checkSession: checkSession
        )
        self.observeOrdersUseCase = DefaultObserveOrdersUseCase(repository: repository)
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
