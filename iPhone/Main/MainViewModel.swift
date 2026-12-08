import Foundation
import Session
import Tracking

@MainActor
@Observable
final class MainViewModel {
    enum Phase: Hashable {
        case splash
        case welcome
        case onboarding
        case main
    }

    private(set) var phase: Phase = .splash

    private let checkSession: CheckSessionUseCase
    private let requestTrackingConsent: RequestTrackingConsentUseCase
    private let clock: any Clock<Duration>

    private let splashDuration: Duration = .seconds(1.2)

    private let settleAfterAuthentication: Duration = .milliseconds(500)

    init(
        checkSession: CheckSessionUseCase,
        requestTrackingConsent: RequestTrackingConsentUseCase,
        clock: any Clock<Duration>
    ) {
        self.checkSession = checkSession
        self.requestTrackingConsent = requestTrackingConsent
        self.clock = clock
    }

    func onAppear() async {
        guard phase == .splash else { return }
        try? await clock.sleep(for: splashDuration)
        guard phase == .splash else { return }
        if checkSession().isLoggedIn { enterTheShop() } else { phase = .welcome }
    }

    func continueAsGuest() {
        enterTheShop()
    }

    func authenticationFinished() {
        Task {
            try? await clock.sleep(for: settleAfterAuthentication)
            enterTheShop()
        }
    }

    private func enterTheShop() {
        phase = .main
        Task { await requestTrackingConsent() }
    }
}
