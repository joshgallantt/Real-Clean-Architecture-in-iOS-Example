import Product
import SnapshotTestSupport
import SwiftUI
import Testing
@testable import SearchUI
import SnapshotTesting

@MainActor
@Test("The categories list offers every category, and a way to see everything")
func theCategoriesListOffersEveryCategory() {
    let categories = CategoriesView(
        categories: [
            ProductCategory(id: CategoryID(rawValue: "home"), name: "Home"),
            ProductCategory(id: CategoryID(rawValue: "beauty"), name: "Beauty"),
            ProductCategory(id: CategoryID(rawValue: "outdoors"), name: "Outdoors")
        ],
        onSelectAll: { _ in },
        onSelect: { _, _ in },
        onSeeAll: { _ in },
        onSee: { _, _ in }
    )

    assertSnapshots(
        of: categories,
        layout: .device(config: .iPhone13),
        fileID: #fileID,
        file: #filePath,
        testName: #function,
        line: #line,
        column: #column
    )
}

@MainActor
@Test("A shop with nothing in it still renders, rather than collapsing to nothing")
func anEmptyCategoriesListStillRenders() {
    let categories = CategoriesView(categories: [], onSelectAll: { _ in }, onSelect: { _, _ in }, onSeeAll: { _ in }, onSee: { _, _ in })

    assertSnapshots(
        of: categories,
        layout: .device(config: .iPhone13),
        fileID: #fileID,
        file: #filePath,
        testName: #function,
        line: #line,
        column: #column
    )
}
