public import Foundation
public import Money

public struct Order: Equatable, Sendable, Identifiable {
    public let id: OrderID
    public let lines: [OrderLine]
    public let placedAt: Date

    public let paymentReference: PaymentReference

    public init(
        id: OrderID,
        lines: [OrderLine],
        placedAt: Date,
        paymentReference: PaymentReference
    ) {
        self.id = id
        self.lines = lines
        self.placedAt = placedAt
        self.paymentReference = paymentReference
    }

    public var total: Money? {
        Money.total(of: lines.map(\.lineTotal))
    }

    public var itemCount: Int {
        lines.reduce(0) { $0 + $1.quantity }
    }
}
