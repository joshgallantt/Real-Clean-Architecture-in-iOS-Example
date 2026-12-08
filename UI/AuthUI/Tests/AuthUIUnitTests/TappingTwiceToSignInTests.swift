import SheetUITestSupport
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
@Suite("Tapping twice to sign in")
struct TappingTwiceToSignInTests {
    private let sheetPresenting = SpySheetPresenting()
    private let trackElementInteraction = SpyTrackElementInteractionUseCase()
    private let context = TrackingContext.screen("welcome")

    private func makeWelcome() -> WelcomeScreenViewModel {
        WelcomeScreenViewModel(
            presenter: AuthPresenter(
                sheetPresenting: sheetPresenting,
                loginUseCase: SpyLoginUseCase(),
                createAccountUseCase: SpyCreateAccountUseCase(),
                checkSession: StubCheckSessionUseCase(.guest),
                trackElementView: SpyTrackElementViewUseCase(),
                trackElementInteraction: SpyTrackElementInteractionUseCase(),
                trackEvent: SpyTrackEventUseCase(),
                clock: TestClock()
            ),
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementInteraction: trackElementInteraction,
            onContinueAsGuest: {},
            onAuthenticated: {}
        )
    }

    @Test("Tapping Log In again while the sheet is up is not a second tap")
    func aSecondLogInTapWhileTheSheetIsUpIsIgnored() async {
        let viewModel = makeWelcome()
        viewModel.didTapLogIn(in: context)
        await sheetPresenting.untilPresented()
        let signingIn = viewModel.inFlight

        viewModel.didTapLogIn(in: context)
        viewModel.didTapCreateAccount(in: context)
        sheetPresenting.userDismissedTheSheet()
        await signingIn?.value

        #expect(trackElementInteraction.events.count == 1)
        #expect(sheetPresenting.presentCount == 1)
    }

    @Test("Backing out of the sheet leaves Create Account ready to be tapped")
    func backingOutLeavesTheButtonsReady() async {
        let viewModel = makeWelcome()
        viewModel.didTapCreateAccount(in: context)
        await sheetPresenting.untilPresented()
        sheetPresenting.userDismissedTheSheet()
        await viewModel.inFlight?.value

        viewModel.didTapCreateAccount(in: context)

        #expect(trackElementInteraction.events.count == 2)
    }

    @Test("A second tap on an entry button while the first is being answered signs in once")
    func aSecondEntryTapWhileAnsweringIsIgnored() async {
        let answers = HeldAnswers<Bool>()
        var authenticated = 0
        let viewModel = AuthEntryButtonViewModel(
            element: "log_in",
            authenticate: { _ in await answers.answer() },
            trackElementInteraction: trackElementInteraction,
            onAuthenticated: { authenticated += 1 }
        )
        viewModel.didTap(in: context)
        await answers.asked(1)
        let signingIn = viewModel.inFlight

        viewModel.didTap(in: context)
        answers.give(true, toAsk: 1)
        await signingIn?.value

        #expect(trackElementInteraction.events.count == 1)
        #expect(answers.asks == 1)
        #expect(authenticated == 1)
    }

    @Test("An entry button that was answered no can be tapped again")
    func anEntryButtonAnsweredNoIsReadyAgain() async {
        let answers = HeldAnswers<Bool>()
        let viewModel = AuthEntryButtonViewModel(
            element: "log_in",
            authenticate: { _ in await answers.answer() },
            trackElementInteraction: trackElementInteraction,
            onAuthenticated: {}
        )
        viewModel.didTap(in: context)
        await answers.asked(1)
        answers.give(false, toAsk: 1)
        await viewModel.inFlight?.value

        viewModel.didTap(in: context)
        await answers.asked(2)

        #expect(answers.asks == 2)
    }
}
