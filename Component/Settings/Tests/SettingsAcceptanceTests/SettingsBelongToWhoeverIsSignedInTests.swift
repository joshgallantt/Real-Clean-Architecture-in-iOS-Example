import Foundation
import Testing
import Settings

@MainActor
@Suite("Settings belong to whoever is signed in")
struct SettingsBelongToWhoeverIsSignedInTests {
    @Test(
        "The user still has their settings when they come back",
        arguments: SettingKey.allCases
    )
    func settingsSurviveLeaving(_ key: SettingKey) async {
        let defaults = Settings()
        let user = User(signedInAs: 42)
        await user.turn(key, !defaults.value(for: key))

        let returning = user.leaveAndComeBack()

        #expect(await returning.isOn(key) == !defaults.value(for: key))
        for other in SettingKey.allCases where other != key {
            #expect(await returning.isOn(other) == defaults.value(for: other))
        }
    }

    @Test("The user who signs out while a setting is still being written does not hand it to the guest who follows")
    func signingOutWhileASettingIsBeingWritten() async {
        let asAGuest = await User().sees(.pushNotifications)
        let user = User(signedInAs: 1)
        let turning = await user.startsTurningWhileTheDiskIsSlow(.pushNotifications, !asAGuest)

        user.signOut()
        await user.theDiskFinishes(turning)

        #expect(await user.sees(.pushNotifications) == asAGuest)
    }

    @Test("The user does not see another user's settings")
    func settingsAreNotShared() async {
        let user = User(signedInAs: 1)
        await user.turn(.pushNotifications, true)

        user.signIn(asUserId: 2)
        #expect(await user.isOn(.pushNotifications) == false)

        user.signIn(asUserId: 1)
        #expect(await user.isOn(.pushNotifications) == true)
    }

    @Test("The user who signs in and back out again carries no settings between the guest and the account")
    func guestAndAccountSettingsAreKeptApart() async {
        let user = User()
        await user.turn(.pushNotifications, true)

        user.signIn(asUserId: 42)
        #expect(await user.isOn(.pushNotifications) == false)

        await user.turn(.bagChangesSection, false)
        user.signOut()

        #expect(await user.isOn(.pushNotifications) == true)
        #expect(await user.isOn(.bagChangesSection) == true)
    }
}
