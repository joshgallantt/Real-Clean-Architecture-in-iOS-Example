public import Session

public struct DefaultSetSettingUseCase: SetSettingUseCase {
    private let repository: SettingsRepository
    private let getSession: GetSessionUseCase

    public init(repository: SettingsRepository, getSession: GetSessionUseCase) {
        self.repository = repository
        self.getSession = getSession
    }

    @MainActor
    public func callAsFunction(_ key: SettingKey, isOn: Bool) async -> Result<Void, SettingsError> {
        guard SettingKey.offered(signedIn: getSession().isLoggedIn).contains(key) else {
            return .failure(.unauthenticated)
        }

        do {
            try repository.save(repository.settings.setting(key, to: isOn))
            return .success(())
        } catch {
            return .failure(.unavailable)
        }
    }
}
