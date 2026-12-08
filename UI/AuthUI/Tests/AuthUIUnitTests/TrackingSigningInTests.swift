@testable import AuthUITestSupport
import Foundation
import SessionTestSupport
import SheetUITestSupport
import TestClock
import Testing
import Tracking
import TrackingTestSupport
import Session
@testable import AuthUIDI

@MainActor
@Suite("What signing in tells the shop")
struct TrackingSigningInTests {
    private let views = SpyTrackElementViewUseCase()
    private let taps = SpyTrackElementInteractionUseCase()
    private let reported = SpyTrackEventUseCase()

    private func sheet(
        _ mode: AuthMode,
        login: SpyLoginUseCase,
        createAccount: SpyCreateAccountUseCase
    ) -> AuthViewModel {
        let viewModel = AuthViewModel(
            mode: mode,
            prompt: nil,
            loginUseCase: login,
            createAccountUseCase: createAccount,
            checkSession: StubCheckSessionUseCase(.guest),
            trackElementView: views,
            trackElementInteraction: taps,
            trackEvent: reported,
            onAuthenticated: {}
        )
        viewModel.firstName = "Ada"
        viewModel.email = "ada@example.com"
        viewModel.password = "hunter2"
        return viewModel
    }

    private let home = TrackingContext.screen("home")

    @Test("The sheet opened to log in is seen on the screen it was opened over, and is not a screen itself")
    func logInSheet() {
        sheet(.logIn, login: SpyLoginUseCase(), createAccount: SpyCreateAccountUseCase()).didAppear(in: home)

        #expect(views.events == [TrackingEvent(name: .elementViewed, context: home, items: [], properties: ["element": "auth_log_in"])])
    }

    @Test("Switching to creating an account is a tap on the way there, then a view of what it became")
    func switchingMode() {
        let viewModel = sheet(.logIn, login: SpyLoginUseCase(), createAccount: SpyCreateAccountUseCase())

        viewModel.switchToPeerMode(in: home)

        #expect(taps.events == [TrackingEvent(name: .elementSelected, context: home, items: [], properties: ["element": "switch_to_create_account"])])
        #expect(views.events == [TrackingEvent(name: .elementViewed, context: home, items: [], properties: ["element": "auth_create_account"])])
    }

    @Test("A shopper who logs in is a submit, then a login by email")
    func loggingIn() async {
        await sheet(.logIn, login: SpyLoginUseCase(), createAccount: SpyCreateAccountUseCase()).submit(in: home)

        #expect(taps.events == [TrackingEvent(name: .elementSelected, context: home, items: [], properties: ["element": "log_in_submit"])])
        #expect(reported.events == [
            TrackingEvent(name: .signedIn, context: home, items: [], properties: ["method": "email"])
        ])
        #expect(views.events.isEmpty)
    }

    @Test("A shopper who creates an account is a sign-up by email, not a login")
    func signingUp() async {
        await sheet(.createAccount, login: SpyLoginUseCase(), createAccount: SpyCreateAccountUseCase()).submit(in: home)

        #expect(taps.events == [TrackingEvent(name: .elementSelected, context: home, items: [], properties: ["element": "create_account_submit"])])
        #expect(reported.events == [
            TrackingEvent(name: .signedUp, context: home, items: [], properties: ["method": "email"])
        ])
    }

    @Test("A refused login is a submit and an error seen, and nobody signed in")
    func refused() async {
        let login = SpyLoginUseCase()
        login.result = .failure(.invalidCredentials)

        await sheet(.logIn, login: login, createAccount: SpyCreateAccountUseCase()).submit(in: home)

        #expect(taps.events == [TrackingEvent(name: .elementSelected, context: home, items: [], properties: ["element": "log_in_submit"])])
        #expect(views.events == [TrackingEvent(name: .elementViewed, context: home, items: [], properties: ["element": "auth_error"])])
        #expect(reported.events.isEmpty)
    }

    @Test("A submit that cannot go anywhere yet is not a submit")
    func cannotSubmit() async {
        let viewModel = sheet(.logIn, login: SpyLoginUseCase(), createAccount: SpyCreateAccountUseCase())
        viewModel.password = ""

        await viewModel.submit(in: home)

        #expect(taps.events.isEmpty)
    }
}

@MainActor
@Suite("What the welcome screen tells the shop")
struct TrackingTheWelcomeScreenTests {
    private let screens = SpyTrackScreenViewUseCase()
    private let taps = SpyTrackElementInteractionUseCase()
    private let welcome = "welcome"

    private func makeViewModel() -> WelcomeScreenViewModel {
        WelcomeScreenViewModel(
            presenter: AuthPresenter(
                sheetPresenting: SpySheetPresenting(),
                loginUseCase: SpyLoginUseCase(),
                createAccountUseCase: SpyCreateAccountUseCase(),
                checkSession: StubCheckSessionUseCase(.authenticated(.fixture())),
                trackElementView: SpyTrackElementViewUseCase(),
                trackElementInteraction: SpyTrackElementInteractionUseCase(),
                trackEvent: SpyTrackEventUseCase(),
                clock: TestClock()
            ),
            trackScreenView: screens,
            trackElementInteraction: taps,
            onContinueAsGuest: {},
            onAuthenticated: {}
        )
    }

    @Test("Arriving is a view of the welcome screen")
    func screenView() {
        makeViewModel().didAppear(in: .screen(welcome))

        #expect(screens.events == [TrackingEvent(name: .screenViewed, context: .screen(welcome), items: [], properties: [:])])
    }

    @Test("Each way in is reported by its own name, on the welcome screen")
    func eachWayIn() async {
        let viewModel = makeViewModel()

        viewModel.didTapLogIn(in: .screen("welcome"))
        await viewModel.inFlight?.value
        viewModel.didTapCreateAccount(in: .screen("welcome"))
        await viewModel.inFlight?.value
        viewModel.didContinueAsGuest(in: .screen("welcome"))

        #expect(taps.events == [
            TrackingEvent(name: .elementSelected, context: .screen(welcome), items: [], properties: ["element": "log_in"]),
            TrackingEvent(name: .elementSelected, context: .screen(welcome), items: [], properties: ["element": "create_account"]),
            TrackingEvent(name: .elementSelected, context: .screen(welcome), items: [], properties: ["element": "continue_as_guest"])
        ])
    }
}
