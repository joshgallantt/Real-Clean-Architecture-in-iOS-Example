public protocol ObserveOfferedSettingsUseCase: Sendable {
    @MainActor
    func callAsFunction() -> AsyncStream<[Setting]>
}

public protocol ObserveSettingUseCase: Sendable {
    @MainActor
    func callAsFunction(_ key: SettingKey) -> AsyncStream<Bool>
}

public protocol SetSettingUseCase: Sendable {
    func callAsFunction(_ key: SettingKey, isOn: Bool) async -> Result<Void, SettingsError>
}
