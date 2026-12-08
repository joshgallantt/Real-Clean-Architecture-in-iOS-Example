import Session
import SessionTestSupport
import SheetUITestSupport
import SnapshotTestSupport
import SwiftUI
import TestClock
import Testing
import Tracking
import TrackingTestSupport
import SnapshotTesting
@testable import AuthUIDI

@MainActor
@Test("The welcome screen offers signing in and carrying on as a guest")
func theWelcomeScreenOffersBothWaysIn() {
    let screen = WelcomeScreenView(
        viewModel: WelcomeScreenViewModel(
            presenter: AuthPresenter(
                sheetPresenting: SpySheetPresenting(),
                loginUseCase: SpyLoginUseCase(),
                createAccountUseCase: SpyCreateAccountUseCase(),
                checkSession: StubCheckSessionUseCase(.guest),
                trackElementView: SpyTrackElementViewUseCase(),
                trackElementInteraction: SpyTrackElementInteractionUseCase(),
                trackEvent: SpyTrackEventUseCase(),
                clock: TestClock()
            ),
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase(),
            onContinueAsGuest: {},
            onAuthenticated: {}
        )
    )

    assertSnapshots(of: screen, layout: .device(config: .iPhone13), fileID: #fileID, file: #filePath, testName: #function, line: #line, column: #column)
}
