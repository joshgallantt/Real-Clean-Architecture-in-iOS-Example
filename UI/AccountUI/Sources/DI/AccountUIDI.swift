public import SwiftUI
public import AccountUI
public import Session
public import AuthUIDI
public import Tracking
import TrackingUI

public struct AccountUIDI {
    private let checkSession: CheckSessionUseCase
    private let observeSession: ObserveSessionUseCase
    private let logoutUseCase: LogoutUseCase
    private let authUIDI: AuthUIDI
    private let navigation: any AccountNavigation
    private let trackScreenView: TrackScreenViewUseCase
    private let trackElementInteraction: TrackElementInteractionUseCase

    public init(
        checkSession: CheckSessionUseCase,
        observeSession: ObserveSessionUseCase,
        logoutUseCase: LogoutUseCase,
        authUIDI: AuthUIDI,
        navigation: any AccountNavigation,
        trackScreenView: TrackScreenViewUseCase,
        trackElementInteraction: TrackElementInteractionUseCase
    ) {
        self.checkSession = checkSession
        self.observeSession = observeSession
        self.logoutUseCase = logoutUseCase
        self.authUIDI = authUIDI
        self.navigation = navigation
        self.trackScreenView = trackScreenView
        self.trackElementInteraction = trackElementInteraction
    }

    @MainActor
    public func mainView() -> some View {
        AccountScreenView(
            viewModel: AccountScreenViewModel(
                checkSession: checkSession,
                observeSession: observeSession,
                logoutUseCase: logoutUseCase,
                navigation: navigation,
                trackScreenView: trackScreenView,
                trackElementInteraction: trackElementInteraction
            ),
            loginButton: AnyView(
                authUIDI.loginButtonView(title: "Log In", onAuthenticated: {})
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
            )
        )
        .trackingScreen(AccountTrackingPlan.screen)
    }
}
