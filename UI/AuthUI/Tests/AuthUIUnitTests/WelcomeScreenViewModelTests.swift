import SheetUITestSupport
@testable import AuthUITestSupport
import Foundation
import SessionTestSupport
import TestClock
import Testing
import Tracking
import TrackingTestSupport
import Session
import SheetUI
@testable import AuthUIDI

@MainActor
@Suite("The welcome screen")
struct WelcomeScreenViewModelTests {
    private func makePresenter(
        checkSession: StubCheckSessionUseCase,
        sheetPresenting: SpySheetPresenting
    ) -> AuthPresenter {
        AuthPresenter(
            sheetPresenting: sheetPresenting,
            loginUseCase: SpyLoginUseCase(),
            createAccountUseCase: SpyCreateAccountUseCase(),
            checkSession: checkSession,
            trackElementView: SpyTrackElementViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase(),
            trackEvent: SpyTrackEventUseCase(),
            clock: TestClock()
        )
    }

    @Test("Continuing as a guest tells the app so, without presenting anything to sign in with")
    func continuingAsGuest() {
        let sheetPresenting = SpySheetPresenting()
        var continuedAsGuest = false
        var authenticated = false
        let viewModel = WelcomeScreenViewModel(
            presenter: makePresenter(checkSession: StubCheckSessionUseCase(.guest), sheetPresenting: sheetPresenting),
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase(),
            onContinueAsGuest: { continuedAsGuest = true },
            onAuthenticated: { authenticated = true }
        )

        viewModel.didContinueAsGuest(in: .screen("welcome"))

        #expect(continuedAsGuest)
        #expect(authenticated == false)
        #expect(sheetPresenting.presentCount == 0)
    }

    @Test("Tapping Log In while already signed in needs no sheet at all")
    func logInWhenAlreadySignedIn() async {
        let checkSession = StubCheckSessionUseCase(.guest)
        checkSession.session = .authenticated(.fixture())
        let sheetPresenting = SpySheetPresenting()
        var authenticated = false
        let viewModel = WelcomeScreenViewModel(
            presenter: makePresenter(checkSession: checkSession, sheetPresenting: sheetPresenting),
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase(),
            onContinueAsGuest: {},
            onAuthenticated: { authenticated = true }
        )

        viewModel.didTapLogIn(in: .screen("welcome"))
        await viewModel.inFlight?.value

        #expect(authenticated)
        #expect(sheetPresenting.presentCount == 0)
    }

    @Test("A guest who backs out of the sheet is not told they are authenticated")
    func logInBackingOut() async {
        let sheetPresenting = SpySheetPresenting()
        var authenticated = false
        let viewModel = WelcomeScreenViewModel(
            presenter: makePresenter(checkSession: StubCheckSessionUseCase(.guest), sheetPresenting: sheetPresenting),
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase(),
            onContinueAsGuest: {},
            onAuthenticated: { authenticated = true }
        )

        viewModel.didTapLogIn(in: .screen("welcome"))
        await sheetPresenting.untilPresented()
        sheetPresenting.userDismissedTheSheet()
        await viewModel.inFlight?.value

        #expect(sheetPresenting.presentCount == 1)
        #expect(sheetPresenting.screens == ["welcome"])
        #expect(authenticated == false)
    }

    @Test("Tapping Create Account while already signed in needs no sheet at all")
    func createAccountWhenAlreadySignedIn() async {
        let checkSession = StubCheckSessionUseCase(.guest)
        checkSession.session = .authenticated(.fixture())
        let sheetPresenting = SpySheetPresenting()
        var authenticated = false
        let viewModel = WelcomeScreenViewModel(
            presenter: makePresenter(checkSession: checkSession, sheetPresenting: sheetPresenting),
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase(),
            onContinueAsGuest: {},
            onAuthenticated: { authenticated = true }
        )

        viewModel.didTapCreateAccount(in: .screen("welcome"))
        await viewModel.inFlight?.value

        #expect(authenticated)
        #expect(sheetPresenting.presentCount == 0)
    }
}
