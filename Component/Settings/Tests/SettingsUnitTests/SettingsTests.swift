import Foundation
import Testing
@testable import Settings

@Suite("Settings")
struct SettingsTests {
    @Test("A new Settings starts at the app's defaults")
    func defaults() {
        let settings = Settings([:])

        #expect(settings.value(for: .pushNotifications) == false)
        #expect(settings.value(for: .bagChangesSection) == true)
        #expect(settings.value(for: .favoritesStockAlertsSection) == true)
    }

    @Test("Setting one key changes only that key", arguments: SettingKey.allCases)
    func settingOneKeyChangesOnlyThatKey(_ key: SettingKey) {
        let before = Settings([:])

        let after = before.setting(key, to: !before.value(for: key))

        #expect(after.value(for: key) == !before.value(for: key))
        for other in SettingKey.allCases where other != key {
            #expect(after.value(for: other) == before.value(for: other))
        }
    }

    @Test("Setting a key never changes the value it was asked of")
    func sideEffectFree() {
        let before = Settings([:])
        _ = before.setting(.pushNotifications, to: true)

        #expect(before.value(for: .pushNotifications) == false)
    }

    @Test("Two Settings holding the same values are the same")
    func equality() {
        #expect(Settings([:]) == Settings([:]))
        #expect(Settings([:]).setting(.pushNotifications, to: true) != Settings([:]))
    }
}
