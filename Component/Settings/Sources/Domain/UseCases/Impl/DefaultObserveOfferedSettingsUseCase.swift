public import Session

public struct DefaultObserveOfferedSettingsUseCase: ObserveOfferedSettingsUseCase {
    private enum Change {
        case settings(Settings)
        case signedIn(Bool)
    }

    private let repository: SettingsRepository
    private let observeSession: ObserveSessionUseCase

    public init(repository: SettingsRepository, observeSession: ObserveSessionUseCase) {
        self.repository = repository
        self.observeSession = observeSession
    }

    @MainActor
    public func callAsFunction() -> AsyncStream<[Setting]> {
        let settingsValues = repository.settingsValues()
        let sessionValues = observeSession()
        let (changes, change) = AsyncStream.makeStream(of: Change.self)
        let (offered, offer) = AsyncStream.makeStream(of: [Setting].self)

        let followingSettings = Task { @MainActor in
            for await settings in settingsValues {
                change.yield(.settings(settings))
            }
        }
        let followingSession = Task { @MainActor in
            for await session in sessionValues {
                change.yield(.signedIn(session.isLoggedIn))
            }
        }
        let offering = Task { @MainActor in
            var settings: Settings?
            var signedIn: Bool?
            for await change in changes {
                switch change {
                case .settings(let latest):
                    settings = latest
                case .signedIn(let latest):
                    signedIn = latest
                }
                if let settings, let signedIn {
                    offer.yield(Setting.offered(from: settings, signedIn: signedIn))
                }
            }
        }
        offer.onTermination = { _ in
            followingSettings.cancel()
            followingSession.cancel()
            offering.cancel()
        }
        return offered
    }
}
