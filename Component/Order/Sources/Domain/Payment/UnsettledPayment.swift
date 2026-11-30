public struct UnsettledPayment: Sendable {
    private var lines: [OrderLine] = []
    private var attempt = PaymentAttempt()

    public init() {}

    public mutating func attempt(for lines: [OrderLine]) -> PaymentAttempt {
        if lines != self.lines {
            self.lines = lines
            attempt = PaymentAttempt()
        }
        return attempt
    }

    public mutating func settle() {
        lines = []
        attempt = PaymentAttempt()
    }
}
