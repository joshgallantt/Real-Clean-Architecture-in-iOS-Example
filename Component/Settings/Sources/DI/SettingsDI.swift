import Foundation
public import Session
public import Settings
public import SettingsData

public struct SettingsDI {
    private let repository: SettingsRepository

    public let observeOfferedSettingsUseCase: ObserveOfferedSettingsUseCase
    public let observeSettingUseCase: ObserveSettingUseCase
    public let setSettingUseCase: SetSettingUseCase

    @MainActor
    public init(
        getSession: GetSessionUseCase,
        observeSession: ObserveSessionUseCase,
        store: SettingsStore
    ) {
        let repository = DefaultSettingsRepository(
            store: store,
            session: { getSession() },
            sessionValues: observeSession()
        )
        self.repository = repository

        self.observeOfferedSettingsUseCase = DefaultObserveOfferedSettingsUseCase(
            repository: repository,
            observeSession: observeSession
        )
        self.observeSettingUseCase = DefaultObserveSettingUseCase(repository: repository)
        self.setSettingUseCase = DefaultSetSettingUseCase(repository: repository, getSession: getSession)
    }
}
