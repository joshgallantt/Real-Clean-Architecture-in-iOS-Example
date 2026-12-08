public import SwiftUI
public import Session
public import SheetUI
public import Tracking
import TrackingUI

public struct AuthUIDI {
    public let presenter: AuthPresenter
    private let trackScreenView: TrackScreenViewUseCase
    private let trackElementInteraction: TrackElementInteractionUseCase

    @MainActor
    public init(
        loginUseCase: LoginUseCase,
        createAccountUseCase: CreateAccountUseCase,
        checkSessionUseCase: CheckSessionUseCase,
        sheetPresenting: SheetPresenting,
        trackScreenView: TrackScreenViewUseCase,
        trackElementView: TrackElementViewUseCase,
        trackElementInteraction: TrackElementInteractionUseCase,
        trackEvent: TrackEventUseCase,
        clock: any Clock<Duration>
    ) {
        self.presenter = AuthPresenter(
            sheetPresenting: sheetPresenting,
            loginUseCase: loginUseCase,
            createAccountUseCase: createAccountUseCase,
            checkSession: checkSessionUseCase,
            trackElementView: trackElementView,
            trackElementInteraction: trackElementInteraction,
            trackEvent: trackEvent,
            clock: clock
        )
        self.trackScreenView = trackScreenView
        self.trackElementInteraction = trackElementInteraction
    }

    @MainActor
    public func loginButtonView(title: String, onAuthenticated: @escaping () -> Void) -> some View {
        AuthEntryButton(
            viewModel: AuthEntryButtonViewModel(
                element: AuthTrackingPlan.logIn,
                authenticate: { [presenter] screen in await presenter.logIn(on: screen) },
                trackElementInteraction: trackElementInteraction,
                onAuthenticated: onAuthenticated
            ),
            title: title
        )
    }

    @MainActor
    public func welcomeView(
        onContinueAsGuest: @escaping () -> Void,
        onAuthenticated: @escaping () -> Void
    ) -> some View {
        WelcomeScreenView(
            viewModel: WelcomeScreenViewModel(
                presenter: presenter,
                trackScreenView: trackScreenView,
                trackElementInteraction: trackElementInteraction,
                onContinueAsGuest: onContinueAsGuest,
                onAuthenticated: onAuthenticated
            )
        )
        .trackingScreen(AuthTrackingPlan.welcome)
    }
}
