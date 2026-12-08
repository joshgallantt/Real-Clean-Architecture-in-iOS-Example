public import Foundation
public import Session
public import Tracking

@MainActor
@Observable
public final class AccountScreenViewModel {
    private(set) var session: Session = .guest

    private let checkSession: CheckSessionUseCase
    private let observeSession: ObserveSessionUseCase
    private let logoutUseCase: LogoutUseCase
    private let navigation: any AccountNavigation
    private let trackScreenView: TrackScreenViewUseCase
    private let trackElementInteraction: TrackElementInteractionUseCase
    @ObservationIgnored private var following: [Task<Void, Never>] = []
    @ObservationIgnored private var isLoggingOut = false

    var currentUser: User? { session.user }

    public init(
        checkSession: CheckSessionUseCase,
        observeSession: ObserveSessionUseCase,
        logoutUseCase: LogoutUseCase,
        navigation: any AccountNavigation,
        trackScreenView: TrackScreenViewUseCase,
        trackElementInteraction: TrackElementInteractionUseCase
    ) {
        self.checkSession = checkSession
        self.observeSession = observeSession
        self.logoutUseCase = logoutUseCase
        self.navigation = navigation
        self.trackScreenView = trackScreenView
        self.trackElementInteraction = trackElementInteraction
    }

    deinit {
        for task in following {
            task.cancel()
        }
    }

    func onAppear() {
        session = checkSession()

        guard following.isEmpty else { return }
        let sessions = observeSession()
        following.append(Task { [weak self] in
            for await session in sessions {
                self?.session = session
            }
        })
    }

    func didAppear(in context: TrackingContext) {
        trackScreenView(context.screen)
    }

    func didTapLogOut(in context: TrackingContext) async {
        guard !isLoggingOut else { return }
        isLoggingOut = true
        defer { isLoggingOut = false }
        trackElementInteraction(AccountTrackingPlan.logOut, about: [], in: context)
        await logoutUseCase()
    }

    func didTapOrders(in context: TrackingContext) {
        trackElementInteraction(AccountTrackingPlan.orders, about: [], in: context)
        navigation.openOrderHistory(from: context.screen)
    }

    func didTapSettings(in context: TrackingContext) {
        trackElementInteraction(AccountTrackingPlan.settings, about: [], in: context)
        navigation.openSettings()
    }
}
