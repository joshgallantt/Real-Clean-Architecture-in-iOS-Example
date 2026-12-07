public protocol SettingsRepository: Sendable {
    @MainActor
    var settings: Settings { get }

    @MainActor
    func settingsValues() -> AsyncStream<Settings>

    @MainActor
    func settingValues(_ key: SettingKey) -> AsyncStream<Bool>

    @MainActor
    func save(_ settings: Settings) async throws
}
