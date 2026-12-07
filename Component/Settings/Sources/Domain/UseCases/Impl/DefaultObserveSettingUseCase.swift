public struct DefaultObserveSettingUseCase: ObserveSettingUseCase {
    private let repository: SettingsRepository

    public init(repository: SettingsRepository) {
        self.repository = repository
    }

    @MainActor
    public func callAsFunction(_ key: SettingKey) -> AsyncStream<Bool> {
        repository.settingValues(key)
    }
}
