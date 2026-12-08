import Session
import Settings
import SettingsData

@MainActor
final class InMemorySettingsStore: SettingsStore {
    private var kept: [String: Settings] = [:]

    func getSettings(for session: Session) -> Settings {
        guard let settings = kept[SettingsKey(for: session).name] else { return Settings([:]) }
        return settings
    }

    func setSettings(_ settings: Settings, for session: Session) {
        kept[SettingsKey(for: session).name] = settings
    }
}
