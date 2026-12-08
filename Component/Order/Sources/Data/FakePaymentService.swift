import Foundation
public import Money
public import Order

public struct FakePaymentService: PaymentService {
    public enum Outcome: Sendable {
        case succeeds
        case declines
        case unavailable
    }

    private let outcome: Outcome

    public init(_ outcome: Outcome) {
        self.outcome = outcome
    }

    public func pay(_ amount: Money, attempt: PaymentAttempt) async -> Result<PaymentReference, PaymentFailure> {
        switch outcome {
        case .succeeds: .success(PaymentReference(rawValue: attempt.rawValue))
        case .declines: .failure(.declined)
        case .unavailable: .failure(.unavailable)
        }
    }
}
