import Foundation
import SwiftUI
import Session
import AuthUI
import Tracking

@MainActor
@Observable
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
    private let checkSession: CheckSessionUseCase
    private let trackElementView: TrackElementViewUseCase
    private let trackElementInteraction: TrackElementInteractionUseCase
    private let trackEvent: TrackEventUseCase
    private let onAuthenticated: () -> Void

    init(
        mode: AuthMode,
        prompt: AuthenticationPrompt?,
        loginUseCase: LoginUseCase,
        createAccountUseCase: CreateAccountUseCase,
        checkSession: CheckSessionUseCase,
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
        self.checkSession = checkSession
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
        trackElementView(AuthTrackingPlan.sheet(for: mode), about: [], in: context)
    }

    func switchToPeerMode(in context: TrackingContext) {
        trackElementInteraction(AuthTrackingPlan.switchMode(to: mode.peer), about: [], in: context)
        defer { trackElementView(AuthTrackingPlan.sheet(for: mode), about: [], in: context) }
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            mode = mode.peer
            error = nil
        }
    }

    func submit(in context: TrackingContext) async {
        guard canSubmit else { return }
        let submitted = mode
        trackElementInteraction(AuthTrackingPlan.submit(for: submitted), about: [], in: context)
        isLoading = true
        defer { isLoading = false }

        switch submitted {
        case .logIn:
            switch await loginUseCase(email: Email(email), password: Password(password)) {
            case .success:
                welcome("Welcome back", as: .signedIn, in: context)
            case .failure(let failure):
                refuse(AuthenticationErrorMessages.message(for: failure), on: submitted, in: context)
            }
        case .createAccount:
            let result = await createAccountUseCase(
                name: PersonName(first: firstName, last: lastName),
                email: Email(email),
                password: Password(password)
            )
            switch result {
            case .success:
                welcome("Welcome", as: .signedUp, in: context)
            case .failure(let failure):
                refuse(AuthenticationErrorMessages.message(for: failure), on: submitted, in: context)
            }
        }
    }

    private func welcome(_ lead: String, as name: EventName, in context: TrackingContext) {
        error = nil
        trackEvent(authenticated(name, in: context))
        confirmationMessage = greeting(lead)
        onAuthenticated()
    }

    private func refuse(_ message: String, on submitted: AuthMode, in context: TrackingContext) {
        guard mode == submitted else { return }
        trackElementView(AuthTrackingPlan.error, about: [], in: context)
        error = message
    }

    private func authenticated(_ name: EventName, in context: TrackingContext) -> TrackingEvent {
        TrackingEvent(name: name, context: context, items: [], properties: ["method": AuthTrackingPlan.Method.email.rawValue])
    }

    private func greeting(_ lead: String) -> String {
        guard let name = checkSession().user?.name.first, !name.isEmpty else {
            return "\(lead)."
        }
        return "\(lead), \(name)."
    }
}
