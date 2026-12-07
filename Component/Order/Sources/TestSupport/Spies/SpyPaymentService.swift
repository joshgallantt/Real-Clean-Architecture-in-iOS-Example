public import Money
public import Order

@MainActor
public final class SpyPaymentService: PaymentService {
    public var outcome: Result<PaymentReference, PaymentFailure> = .success(PaymentReference(rawValue: "ref"))
    public private(set) var amountsAskedFor: [Money] = []
    public private(set) var attemptsAskedAbout: [PaymentAttempt] = []

    public init() {}

    public func pay(_ amount: Money, attempt: PaymentAttempt) async -> Result<PaymentReference, PaymentFailure> {
        amountsAskedFor.append(amount)
        attemptsAskedAbout.append(attempt)
        return outcome
    }
}
