import Foundation
import Money
public import Session

public struct DefaultPlaceOrderUseCase: PlaceOrderUseCase {
    private let repository: OrderRepository
    private let payment: PaymentService
    private let checkSession: CheckSessionUseCase

    public init(repository: OrderRepository, payment: PaymentService, checkSession: CheckSessionUseCase) {
        self.repository = repository
        self.payment = payment
        self.checkSession = checkSession
    }

    @MainActor
    public func callAsFunction(_ lines: [OrderLine], attempt: PaymentAttempt) async -> Result<Order, OrderError> {
        guard checkSession().isLoggedIn else { return .failure(.unauthenticated) }

        guard let amount = Money.total(of: lines.map(\.lineTotal)) else {
            return .failure(.nothingToOrder)
        }

        switch await payment.pay(amount, attempt: attempt) {
        case .failure(let failure):
            return .failure(Self.reason(failure))

        case .success(let reference):
            let order = Order(id: OrderID(), lines: lines, placedAt: Date(), paymentReference: reference)
            repository.save(order)
            return .success(order)
        }
    }

    private static func reason(_ failure: PaymentFailure) -> OrderError {
        switch failure {
        case .declined: .paymentDeclined
        case .unavailable: .unavailable
        }
    }
}
