import Session
import Settings
import SettingsData

@MainActor
final class InMemorySettingsStore: SettingsStore {
    struct KeepsNothing: Error {}

    private let device: Device
    private var kept: [String: Settings] = [:]

    init(on device: Device) {
        self.device = device
    }

    func getSettings(for session: Session) -> Settings {
        guard let settings = kept[SettingsKey(for: session).name] else { return Settings() }
        return settings
    }

    func setSettings(_ settings: Settings, for session: Session) throws {
        guard device == .thatKeepsWhatItIsGiven else { throw KeepsNothing() }
        kept[SettingsKey(for: session).name] = settings
    }
}
