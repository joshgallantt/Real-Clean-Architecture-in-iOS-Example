import Product
import SnapshotTestSupport
import SwiftUI
import Testing
@testable import ProductUI
import SnapshotTesting

@MainActor
@Test("A product card shows the title, the brand and the price")
func aProductCardShowsWhatIsOnOffer() {
    let card = ProductCardView(
        product: AProduct().build(),
        accessory: { AnyView(EmptyView()) },
        leadingAccessory: { AnyView(EmptyView()) }
    )

    assertSnapshots(
        of: card.frame(width: 200),
        layout: .sizeThatFits,
        fileID: #fileID,
        file: #filePath,
        testName: #function,
        line: #line,
        column: #column
    )
}

@MainActor
@Test("A card for something out of stock says so on the card")
func aSoldOutCardSaysSoOnTheCard() {
    let card = ProductCardView(
        product: AProduct().named("Blender").soldOut().build(),
        accessory: { AnyView(EmptyView()) },
        leadingAccessory: { AnyView(EmptyView()) }
    )

    assertSnapshots(
        of: card.frame(width: 200),
        layout: .sizeThatFits,
        fileID: #fileID,
        file: #filePath,
        testName: #function,
        line: #line,
        column: #column
    )
}
