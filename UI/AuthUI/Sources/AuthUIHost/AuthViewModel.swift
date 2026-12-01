import Foundation
import SwiftUI
import Session
import AuthUI
import Tracking

@MainActor
@Observable
/// Martin, *Clean Architecture* (2017), Ch. 23 — Presenters and Humble Objects: state and behaviour
/// live here so the view has nothing in it worth testing. It depends on use case protocols alone —
/// never a repository, a store or a data source.
///
/// Martin, Ch. 10 — Interface Segregation Principle: it is injected the capabilities it calls, not
/// a container that could resolve anything.
final class AuthViewModel {
    private(set) var mode: AuthMode
    var firstName = ""
    var lastName = ""
    var email = ""
    var password = ""
    var isLoading = false
    var error: String?
    private(set) var confirmationMessage: String?

    private let openedMode: AuthMode
    private let prompt: AuthenticationPrompt?
    private let loginUseCase: LoginUseCase
    private let createAccountUseCase: CreateAccountUseCase
    private let getSession: GetSessionUseCase
    private let trackElementView: TrackElementViewUseCase
    private let trackElementInteraction: TrackElementInteractionUseCase
    private let trackEvent: TrackEventUseCase
    private let onAuthenticated: () -> Void

    init(
        mode: AuthMode,
        prompt: AuthenticationPrompt?,
        loginUseCase: LoginUseCase,
        createAccountUseCase: CreateAccountUseCase,
        getSession: GetSessionUseCase,
        trackElementView: TrackElementViewUseCase,
        trackElementInteraction: TrackElementInteractionUseCase,
        trackEvent: TrackEventUseCase,
        onAuthenticated: @escaping () -> Void
    ) {
        self.mode = mode
        self.openedMode = mode
        self.prompt = prompt
        self.loginUseCase = loginUseCase
        self.createAccountUseCase = createAccountUseCase
        self.getSession = getSession
        self.trackElementView = trackElementView
        self.trackElementInteraction = trackElementInteraction
        self.trackEvent = trackEvent
        self.onAuthenticated = onAuthenticated
    }

    var icon: String {
        mode == openedMode ? (prompt?.icon ?? mode.icon) : mode.icon
    }

    var title: String {
        mode == openedMode ? (prompt?.title ?? mode.title) : mode.title
    }

    var subtitle: String {
        mode == openedMode ? (prompt?.message ?? mode.subtitle) : mode.subtitle
    }

    var confirmationTitle: String { mode.confirmationTitle }

    var canSubmit: Bool {
        guard !isLoading else { return false }
        switch mode {
        case .logIn:
            return !email.isEmpty && !password.isEmpty
        case .createAccount:
            return !firstName.isEmpty && !email.isEmpty && !password.isEmpty
        }
    }

    var hasUnsavedInput: Bool {
        confirmationMessage == nil &&
            (!firstName.isEmpty || !lastName.isEmpty || !email.isEmpty || !password.isEmpty)
    }

    func didAppear(in context: TrackingContext) {
        trackElementView(AuthTrackingPlan.sheet(for: mode), in: context)
    }

    func switchToPeerMode(in context: TrackingContext) {
        trackElementInteraction(AuthTrackingPlan.switchMode(to: mode.peer), in: context)
        defer { trackElementView(AuthTrackingPlan.sheet(for: mode), in: context) }
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            mode = mode.peer
            error = nil
        }
    }

    func submit(in context: TrackingContext) async {
        guard canSubmit else { return }
        trackElementInteraction(AuthTrackingPlan.submit(for: mode), in: context)
        error = nil
        isLoading = true
        defer { isLoading = false }

        switch mode {
        case .logIn:
            switch await loginUseCase(email: Email(email), password: Password(password)) {
            case .success:
                trackEvent(authenticated(.signedIn, in: context))
                confirmationMessage = greeting("Welcome back")
                onAuthenticated()
            case .failure(let failure):
                trackElementView(AuthTrackingPlan.error, in: context)
                error = AuthenticationErrorMessages.message(for: failure)
            }
        case .createAccount:
            let result = await createAccountUseCase(
                name: PersonName(first: firstName, last: lastName),
                email: Email(email),
                password: Password(password)
            )
            switch result {
            case .success:
                trackEvent(authenticated(.signedUp, in: context))
                confirmationMessage = greeting("Welcome")
                onAuthenticated()
            case .failure(let failure):
                trackElementView(AuthTrackingPlan.error, in: context)
                error = AuthenticationErrorMessages.message(for: failure)
            }
        }
    }

    /// A shopper got in. Logging in and creating an account are two events, and the name says
    /// which; how they got in is the same for both, because this sheet has one way.
    private func authenticated(_ name: EventName, in context: TrackingContext) -> TrackingEvent {
        TrackingEvent(name: name, context: context, items: [], properties: ["method": AuthTrackingPlan.Method.email.rawValue])
    }

    private func greeting(_ lead: String) -> String {
        guard let name = getSession().user?.name.first, !name.isEmpty else {
            return "\(lead)."
        }
        return "\(lead), \(name)."
    }
}
