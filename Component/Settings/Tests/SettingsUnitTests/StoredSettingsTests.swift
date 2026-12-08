import Foundation
import Testing
import Session
import Settings
import SettingsData

@Suite("Settings as they are kept on the device")
struct StoredSettingsTests {
    @Test("What is written is every setting by name, under values")
    func writesTheShape() throws {
        let written = try StoredSettings(settings: Settings([:]).setting(.pushNotifications, to: true)).data()

        let object = try #require(try JSONSerialization.jsonObject(with: written) as? [String: [String: Bool]])
        let values = try #require(object["values"])
        #expect(Set(values.keys) == Set(SettingKey.allCases.map(\.rawValue)))
        #expect(values[SettingKey.pushNotifications.rawValue] == true)
    }

    @Test("What is read back is what was written")
    func readsBackWhatItWrote() throws {
        let settings = Settings([:]).setting(.pushNotifications, to: true)

        #expect(try StoredSettings(data: StoredSettings(settings: settings).data()).settings == settings)
    }

    @Test("A guest's settings are filed apart from a signed-in shopper's, each under their own name")
    func areFiledByWhoTheyBelongTo() {
        let session = Session.authenticated(
            .init(id: UserID(rawValue: 42), email: Email("ada@example.com"), name: PersonName(first: "Ada", last: nil))
        )

        #expect(SettingsKey(for: .guest).name == "settings.guest")
        #expect(SettingsKey(for: session).name == "settings.42")
    }
}
