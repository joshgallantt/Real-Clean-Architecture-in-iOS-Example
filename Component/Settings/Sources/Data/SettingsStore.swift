public import Session
public import Settings

@MainActor
public protocol SettingsStore {
    func getSettings(for session: Session) -> Settings
    func setSettings(_ settings: Settings, for session: Session) throws
}
