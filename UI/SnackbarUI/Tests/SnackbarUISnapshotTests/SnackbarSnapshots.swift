import SnackbarUI
import SnapshotTestSupport
import SwiftUI
import Testing
@testable import SnackbarUIDI
import SnapshotTesting

@MainActor
@Test("A snackbar shows what happened and offers a way to undo it")
func aSnackbarOffersAWayToUndo() {
    let snackbar = SnackbarView(
        snackbar: Snackbar(
            title: "Added to Bag",
            message: "Kettle",
            icon: "bag.fill",
            action: SnackbarAction(label: "Undo", handler: {})
        ),
        onAction: {},
        onDismiss: {}
    )

    assertSnapshots(
        of: snackbar.frame(width: 390),
        layout: .sizeThatFits,
        fileID: #fileID,
        file: #filePath,
        testName: #function,
        line: #line,
        column: #column
    )
}

@MainActor
@Test("A snackbar with nothing to undo simply says what happened")
func aSnackbarWithoutAnActionJustSaysWhatHappened() {
    let snackbar = SnackbarView(
        snackbar: Snackbar(title: "Off the List", message: "Kettle", icon: nil, action: nil),
        onAction: {},
        onDismiss: {}
    )

    assertSnapshots(
        of: snackbar.frame(width: 390),
        layout: .sizeThatFits,
        fileID: #fileID,
        file: #filePath,
        testName: #function,
        line: #line,
        column: #column
    )
}
