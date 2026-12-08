import Foundation
import Testing
import Settings

@MainActor
@Suite("Changing a setting")
struct ChangingASettingTests {
    @Test(
        "The user who turns a setting changes only that one setting",
        arguments: [
            SettingKey.pushNotifications,
            .bagChangesSection
        ]
    )
    func changingOneLeavesTheRest(_ key: SettingKey) async {
        let user = User()
        let before = await user.offered

        await user.turn(key, !(user.isOn(key) ?? false))

        for other in before.map(\.key) where other != key {
            #expect(await user.isOn(other) == before.first { $0.key == other }?.isOn)
        }
        #expect(await user.isOn(key) == !(before.first { $0.key == key }?.isOn ?? false))
    }

    @Test("The user who changed a setting finds it changed after leaving and coming back")
    func changeIsRemembered() async {
        let user = User()

        await user.turn(.pushNotifications, true)
        let returning = user.leaveAndComeBack()

        #expect(await returning.isOn(.pushNotifications) == true)
    }
}
