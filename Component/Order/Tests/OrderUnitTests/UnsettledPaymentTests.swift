import Foundation
import Testing
@testable import Order

@Suite("A payment nobody has answered for yet")
struct UnsettledPaymentTests {
    @Test("Asking again about the same lines is the same attempt", arguments: 1...5)
    func sameLinesSameAttempt(times: Int) {
        var unsettled = UnsettledPayment()
        let lines = [line(1, quantity: 1, at: 9.99), line(2, quantity: 2, at: 4.50)]

        let first = unsettled.attempt(for: lines)
        let later = (0..<times).map { _ in unsettled.attempt(for: lines) }

        #expect(later.allSatisfy { $0 == first })
    }

    @Test("Different lines are a different attempt")
    func differentLinesDifferentAttempt() {
        var unsettled = UnsettledPayment()

        let first = unsettled.attempt(for: [line(1, quantity: 1, at: 9.99)])
        let second = unsettled.attempt(for: [line(1, quantity: 2, at: 9.99)])

        #expect(first != second)
    }

    @Test("Once a payment is settled, the same lines are a new attempt")
    func settledStartsAgain() {
        var unsettled = UnsettledPayment()
        let lines = [line(1, quantity: 1, at: 9.99)]

        let first = unsettled.attempt(for: lines)
        unsettled.settle()
        let second = unsettled.attempt(for: lines)

        #expect(first != second)
    }

    @Test("Two attempts made from nothing are never the same one")
    func attemptsAreDistinct() {
        #expect(PaymentAttempt() != PaymentAttempt())
    }
}
