public import Foundation
public import Tracking

@MainActor
@Observable
public final class WelcomeScreenViewModel {
    @ObservationIgnored public private(set) var inFlight: Task<Void, Never>?
    @ObservationIgnored private var isSigningIn = false
    private let presenter: AuthPresenter
    private let trackScreenView: TrackScreenViewUseCase
    private let trackElementInteraction: TrackElementInteractionUseCase
    private let onContinueAsGuest: () -> Void
    private let onAuthenticated: () -> Void

    public init(
        presenter: AuthPresenter,
        trackScreenView: TrackScreenViewUseCase,
        trackElementInteraction: TrackElementInteractionUseCase,
        onContinueAsGuest: @escaping () -> Void,
        onAuthenticated: @escaping () -> Void
    ) {
        self.presenter = presenter
        self.trackScreenView = trackScreenView
        self.trackElementInteraction = trackElementInteraction
        self.onContinueAsGuest = onContinueAsGuest
        self.onAuthenticated = onAuthenticated
    }

    func didAppear(in context: TrackingContext) {
        trackScreenView(context.screen)
    }

    func didContinueAsGuest(in context: TrackingContext) {
        trackElementInteraction(AuthTrackingPlan.continueAsGuest, about: [], in: context)
        onContinueAsGuest()
    }

    func didTapLogIn(in context: TrackingContext) {
        guard !isSigningIn else { return }
        isSigningIn = true
        trackElementInteraction(AuthTrackingPlan.logIn, about: [], in: context)
        inFlight = Task {
            let signedIn = await presenter.logIn(on: context.screen)
            isSigningIn = false
            if signedIn { onAuthenticated() }
        }
    }

    func didTapCreateAccount(in context: TrackingContext) {
        guard !isSigningIn else { return }
        isSigningIn = true
        trackElementInteraction(AuthTrackingPlan.createAccount, about: [], in: context)
        inFlight = Task {
            let signedIn = await presenter.createAccount(on: context.screen)
            isSigningIn = false
            if signedIn { onAuthenticated() }
        }
    }
}
