public import SnapshotTesting
public import SwiftUI

@MainActor
public func assertSnapshots<Content: View>(
    of view: Content,
    layout: SwiftUISnapshotLayout,
    fileID: StaticString = #fileID,
    file filePath: StaticString = #filePath,
    testName: String = #function,
    line: UInt = #line,
    column: UInt = #column
) {
    assertSnapshot(
        of: view,
        as: .image(layout: layout),
        fileID: fileID,
        file: filePath,
        testName: testName,
        line: line,
        column: column
    )
    for variant in SnapshotVariant.pairwise where variant != .baseline {
        assertSnapshot(
            of: view.environment(\.layoutDirection, variant.layoutDirection),
            as: .image(layout: layout, traits: variant.traits),
            named: variant.name,
            fileID: fileID,
            file: filePath,
            testName: testName,
            line: line,
            column: column
        )
    }
}
