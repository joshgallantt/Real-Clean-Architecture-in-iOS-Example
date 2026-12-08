import Foundation
import SessionTestSupport
import Testing
import Tracking
import TrackingTestSupport
import Session
@testable import AuthUIDI

@MainActor
@Suite("Logging in while the answer is late")
struct LoggingInWhileAnsweredLateTests {
    private let loginUseCase = SpyLoginUseCaseThatWaits()
    private let context = TrackingContext.screen("home")

    private func makeViewModel() -> AuthViewModel {
        let viewModel = AuthViewModel(
            mode: .logIn,
            prompt: nil,
            loginUseCase: loginUseCase,
            createAccountUseCase: SpyCreateAccountUseCase(),
            checkSession: StubCheckSessionUseCase(.guest),
            trackElementView: SpyTrackElementViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase(),
            trackEvent: SpyTrackEventUseCase(),
            onAuthenticated: {}
        )
        viewModel.email = "ada@example.com"
        viewModel.password = "hunter2"
        return viewModel
    }

    @Test("Trying again keeps saying why the last attempt was refused until the new one is answered")
    func tryingAgainKeepsTheErrorUntilAnswered() async {
        let viewModel = makeViewModel()
        let context = context
        let refused = Task { await viewModel.submit(in: context) }
        await loginUseCase.asked(1)
        loginUseCase.answer(.failure(.invalidCredentials), toAsk: 1)
        await refused.value

        let tryingAgain = Task { await viewModel.submit(in: context) }
        await loginUseCase.asked(2)

        #expect(viewModel.error == "Invalid email or password.")

        loginUseCase.answer(.success(()), toAsk: 2)
        await tryingAgain.value

        #expect(viewModel.error == nil)
        #expect(viewModel.confirmationMessage == "Welcome back.")
    }

    @Test("Submitting again while the first attempt is being answered asks once")
    func submittingTwiceAsksOnce() async {
        let viewModel = makeViewModel()
        let context = context
        let submitting = Task { await viewModel.submit(in: context) }
        await loginUseCase.asked(1)

        await viewModel.submit(in: context)
        loginUseCase.answer(.success(()), toAsk: 1)
        await submitting.value

        #expect(loginUseCase.calls.count == 1)
    }

    @Test("A refusal that arrives after switching to creating an account is not shown there")
    func aRefusalAfterSwitchingModeIsNotShown() async {
        let viewModel = makeViewModel()
        let context = context
        let submitting = Task { await viewModel.submit(in: context) }
        await loginUseCase.asked(1)

        viewModel.switchToPeerMode(in: context)
        loginUseCase.answer(.failure(.invalidCredentials), toAsk: 1)
        await submitting.value

        #expect(viewModel.mode == .createAccount)
        #expect(viewModel.error == nil)
    }
}
