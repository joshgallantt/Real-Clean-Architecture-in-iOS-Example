import Foundation
import OSLog
public import Session
public import Settings

public struct UserDefaultsSettingsStore: SettingsStore {
    private let log = Logger(subsystem: "Settings", category: "Store")

    public init() {}

    public func getSettings(for session: Session) -> Settings {
        guard let data = UserDefaults.standard.data(forKey: SettingsKey(for: session).name) else { return Settings([:]) }
        do {
            return try StoredSettings(data: data).settings
        } catch {
            log.fault("The settings on this device could not be read: \(String(describing: error), privacy: .public)")
            return Settings([:])
        }
    }

    public func setSettings(_ settings: Settings, for session: Session) {
        do {
            UserDefaults.standard.set(try StoredSettings(settings: settings).data(), forKey: SettingsKey(for: session).name)
        } catch {
            log.fault("The settings could not be kept on this device: \(String(describing: error), privacy: .public)")
        }
    }
}
