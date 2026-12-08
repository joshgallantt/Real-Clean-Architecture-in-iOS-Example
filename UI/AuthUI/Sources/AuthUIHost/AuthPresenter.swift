import SwiftUI
public import Session
public import SheetUI
public import AuthUI
public import Tracking

@MainActor
public final class AuthPresenter: AuthPresenting {
    private enum Timing {
        static let confirmation: Duration = .seconds(1)

        static let dismissal: Duration = .milliseconds(350)
    }

    private let sheetPresenting: SheetPresenting
    private let loginUseCase: LoginUseCase
    private let createAccountUseCase: CreateAccountUseCase
    private let checkSession: CheckSessionUseCase
    private let trackElementView: TrackElementViewUseCase
    private let trackElementInteraction: TrackElementInteractionUseCase
    private let trackEvent: TrackEventUseCase
    private let clock: any Clock<Duration>
    private var waiting: [CheckedContinuation<Bool, Never>] = []
    private var didAuthenticate = false
    private var confirmationTask: Task<Void, Never>?

    public init(
        sheetPresenting: SheetPresenting,
        loginUseCase: LoginUseCase,
        createAccountUseCase: CreateAccountUseCase,
        checkSession: CheckSessionUseCase,
        trackElementView: TrackElementViewUseCase,
        trackElementInteraction: TrackElementInteractionUseCase,
        trackEvent: TrackEventUseCase,
        clock: any Clock<Duration>
    ) {
        self.clock = clock
        self.sheetPresenting = sheetPresenting
        self.loginUseCase = loginUseCase
        self.createAccountUseCase = createAccountUseCase
        self.checkSession = checkSession
        self.trackElementView = trackElementView
        self.trackElementInteraction = trackElementInteraction
        self.trackEvent = trackEvent
    }

    @discardableResult
    public func show(_ prompt: AuthenticationPrompt, on screen: String) async -> Bool {
        await authenticate(mode: .logIn, prompt: prompt, on: screen)
    }

    @discardableResult
    func logIn(on screen: String) async -> Bool {
        await authenticate(mode: .logIn, prompt: nil, on: screen)
    }

    @discardableResult
    func createAccount(on screen: String) async -> Bool {
        await authenticate(mode: .createAccount, prompt: nil, on: screen)
    }

    private func authenticate(mode: AuthMode, prompt: AuthenticationPrompt?, on screen: String) async -> Bool {
        if checkSession().isLoggedIn {
            return true
        }
        if !waiting.isEmpty {
            return await withCheckedContinuation { waiting.append($0) }
        }
        return await withCheckedContinuation { continuation in
            waiting.append(continuation)
            present(mode: mode, prompt: prompt, on: screen)
        }
    }

    private func present(mode: AuthMode, prompt: AuthenticationPrompt?, on screen: String) {
        let loginUseCase = loginUseCase
        let createAccountUseCase = createAccountUseCase
        let checkSession = checkSession
        let trackElementView = trackElementView
        let trackElementInteraction = trackElementInteraction
        let trackEvent = trackEvent

        sheetPresenting.present(
            on: screen,
            onDismiss: { [weak self] in self?.sheetWasDismissedByUser() },
            content: {
                AuthSheetView(viewModel: AuthViewModel(
                    mode: mode,
                    prompt: prompt,
                    loginUseCase: loginUseCase,
                    createAccountUseCase: createAccountUseCase,
                    checkSession: checkSession,
                    trackElementView: trackElementView,
                    trackElementInteraction: trackElementInteraction,
                    trackEvent: trackEvent,
                    onAuthenticated: { [weak self] in self?.authenticationSucceeded() }
                ))
            }
        )
    }

    private func authenticationSucceeded() {
        didAuthenticate = true
        confirmationTask = Task { [weak self, clock] in
            try? await clock.sleep(for: Timing.confirmation)
            guard let self, !Task.isCancelled else { return }

            self.sheetPresenting.dismiss()

            try? await clock.sleep(for: Timing.dismissal)
            guard !Task.isCancelled else { return }
            self.finish()
        }
    }

    private func sheetWasDismissedByUser() {
        confirmationTask?.cancel()
        finish()
    }

    private func finish() {
        confirmationTask = nil
        let pending = waiting
        let outcome = didAuthenticate
        waiting = []
        didAuthenticate = false
        pending.forEach { $0.resume(returning: outcome) }
    }
}
