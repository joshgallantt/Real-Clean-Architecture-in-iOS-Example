import Session
import SessionTestSupport
import SnapshotTestSupport
import SwiftUI
import Testing
import Tracking
import TrackingTestSupport
@testable import AccountUI
@testable import AccountUITestSupport
import SnapshotTesting

@MainActor
@Test("A signed-out shopper is offered a way in, not an empty account")
func aSignedOutShopperIsOfferedAWayIn() {
    let screen = AccountScreenView(
        viewModel: AccountScreenViewModel(
            checkSession: StubCheckSessionUseCase(.guest),
            observeSession: SpyObserveSessionUseCase(.guest),
            logoutUseCase: SpyLogoutUseCase(),
            navigation: SpyAccountNavigation(),
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase()
        ),
        loginButton: AnyView(Button("Sign In") {})
    )

    assertSnapshots(of: screen, layout: .device(config: .iPhone13), fileID: #fileID, file: #filePath, testName: #function, line: #line, column: #column)
}
