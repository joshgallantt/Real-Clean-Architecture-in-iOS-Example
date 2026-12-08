import SnapshotTestSupport
import SwiftUI
import Testing
@testable import OnboardingUI
import SnapshotTesting

@MainActor
@Test("The onboarding screen offers a way to continue")
func onboardingScreenOffersAWayToContinue() {
    let screen = OnboardingScreenView(onFinish: {})

    assertSnapshots(
        of: screen,
        layout: .device(config: .iPhone13),
        fileID: #fileID,
        file: #filePath,
        testName: #function,
        line: #line,
        column: #column
    )
}
