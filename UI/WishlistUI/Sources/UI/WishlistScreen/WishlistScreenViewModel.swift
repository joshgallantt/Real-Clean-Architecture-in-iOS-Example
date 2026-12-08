public import Foundation
public import AuthUI
public import Session
public import Settings
public import Tracking

@MainActor
@Observable
public final class WishlistScreenViewModel {
    private(set) var isAuthenticated = false
    private(set) var showsStockAlerts = true

    private let observeSession: ObserveSessionUseCase
    private let observeSetting: ObserveSettingUseCase
    private let authPresenter: AuthPresenting
    private let trackScreenView: TrackScreenViewUseCase
    private let trackElementInteraction: TrackElementInteractionUseCase
    @ObservationIgnored private var following: [Task<Void, Never>] = []
    @ObservationIgnored public private(set) var inFlight: Task<Void, Never>?

    public init(
        observeSession: ObserveSessionUseCase,
        observeSetting: ObserveSettingUseCase,
        authPresenter: AuthPresenting,
        trackScreenView: TrackScreenViewUseCase,
        trackElementInteraction: TrackElementInteractionUseCase
    ) {
        self.observeSession = observeSession
        self.observeSetting = observeSetting
        self.authPresenter = authPresenter
        self.trackScreenView = trackScreenView
        self.trackElementInteraction = trackElementInteraction
    }

    deinit {
        for task in following {
            task.cancel()
        }
    }

    func didAppear(in context: TrackingContext) {
        trackScreenView(context.screen)
    }

    func didTapViewAllFaves(in context: TrackingContext) {
        trackElementInteraction(WishlistTrackingPlan.viewAll, about: [WishlistTrackingPlan.item(WishlistTrackingPlan.faves)], in: context)
    }

    func didTapSignIn(in context: TrackingContext) {
        trackElementInteraction(WishlistTrackingPlan.signIn, about: [], in: context)
        inFlight = Task {
            await authPresenter.show(AuthenticationPrompt(
                title: "Keep Your Faves",
                message: "Sign in and everything you save sticks around.",
                icon: "heart.fill"
            ), on: context.screen)
        }
    }

    func onAppear() {
        guard following.isEmpty else { return }

        let sessions = observeSession()
        following.append(Task { [weak self] in
            for await session in sessions {
                self?.isAuthenticated = session.isLoggedIn
            }
        })

        let settings = observeSetting(.favoritesStockAlertsSection)
        following.append(Task { [weak self] in
            for await isOn in settings {
                self?.showsStockAlerts = isOn
            }
        })
    }
}
