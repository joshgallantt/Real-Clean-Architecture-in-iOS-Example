import Broadcast
import Foundation
public import Order
public import OrderData
public import Session

public struct OrderDI {
    private let repository: OrderRepository

    public let placeOrderUseCase: PlaceOrderUseCase
    public let observeOrdersUseCase: ObserveOrdersUseCase

    @MainActor
    public init(
        getSession: GetSessionUseCase,
        observeSession: ObserveSessionUseCase,
        store: OrderStore,
        payment: PaymentService,
        retryWritesAfter: [Duration],
        clock: any Clock<Duration>
    ) {
        let repository = DefaultOrderRepository(
            store: store,
            owner: { Self.owner(for: getSession()) },
            ownerValues: observeSession().distinct(Self.owner(for:)),
            retryAfter: retryWritesAfter,
            clock: clock
        )
        self.repository = repository

        self.placeOrderUseCase = DefaultPlaceOrderUseCase(
            repository: repository,
            payment: payment,
            getSession: getSession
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
