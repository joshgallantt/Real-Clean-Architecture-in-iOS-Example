import Foundation
import Money
import Order
import Product
import SnapshotTestSupport
import SwiftUI
import Testing
import Tracking
import TrackingTestSupport
import SnapshotTesting
@testable import OrderUI

@MainActor
@Test("A placed order is confirmed with its reference, date and total")
func aPlacedOrderIsConfirmed() {
    assertSnapshots(
        of: OrderConfirmationView(viewModel: OrderConfirmationViewModel(
            order: OrderSummary(anOrder(quantity: 2)),
            trackElementView: SpyTrackElementViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase()
        )),
        layout: .device(config: .iPhone13),
        fileID: #fileID,
        file: #filePath,
        testName: #function,
        line: #line,
        column: #column
    )
}

@MainActor
@Test("A single item is confirmed in the singular, not as one items")
func aSingleItemReadsAsSingular() {
    assertSnapshots(
        of: OrderConfirmationView(viewModel: OrderConfirmationViewModel(
            order: OrderSummary(anOrder(quantity: 1)),
            trackElementView: SpyTrackElementViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase()
        )),
        layout: .device(config: .iPhone13),
        fileID: #fileID,
        file: #filePath,
        testName: #function,
        line: #line,
        column: #column
    )
}

private func anOrder(quantity: Int) -> Order {
    Order(
        id: OrderID(rawValue: "8F2C1A44-0000-0000-0000-000000000000"),
        lines: [
            OrderLine(
                productId: ProductID(rawValue: 1),
                quantity: quantity,
                pricePaid: Money(amount: 24.99, currency: .usd)
            )
        ],
        placedAt: Date(timeIntervalSince1970: 1_700_000_000),
        paymentReference: PaymentReference(rawValue: "ref")
    )
}
