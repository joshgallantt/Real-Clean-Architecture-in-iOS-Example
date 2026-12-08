public import Session

public struct DefaultSetSettingUseCase: SetSettingUseCase {
    private let repository: SettingsRepository
    private let checkSession: CheckSessionUseCase

    public init(repository: SettingsRepository, checkSession: CheckSessionUseCase) {
        self.repository = repository
        self.checkSession = checkSession
    }

    @MainActor
    public func callAsFunction(_ key: SettingKey, isOn: Bool) async -> Result<Void, SettingsError> {
        guard SettingKey.offered(signedIn: checkSession().isLoggedIn).contains(key) else {
            return .failure(.unauthenticated)
        }

        repository.save(repository.settings.setting(key, to: isOn))
        return .success(())
    }
}
