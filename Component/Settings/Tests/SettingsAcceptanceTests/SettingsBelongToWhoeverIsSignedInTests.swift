import Foundation
import Testing
import Settings

@MainActor
@Suite("Settings belong to whoever is signed in")
struct SettingsBelongToWhoeverIsSignedInTests {
    @Test(
        "A shopper's settings are still there when they come back",
        arguments: SettingKey.allCases
    )
    func settingsSurviveLeaving(_ key: SettingKey) async {
        let defaults = Settings()
        let shopper = Shopper(signedInAs: 42)
        await shopper.turn(key, !defaults.value(for: key))

        let returning = shopper.leaveAndComeBack()

        #expect(await returning.isOn(key) == !defaults.value(for: key))
        for other in SettingKey.allCases where other != key {
            #expect(await returning.isOn(other) == defaults.value(for: other))
        }
    }

    @Test("The user who signs out while a setting is still being written does not hand it to the guest who follows")
    func signingOutWhileASettingIsBeingWritten() async {
        let asAGuest = await Shopper().sees(.pushNotifications)
        let shopper = Shopper(signedInAs: 1)
        let turning = await shopper.startsTurningWhileTheDiskIsSlow(.pushNotifications, !asAGuest)

        shopper.signOut()
        await shopper.theDiskFinishes(turning)

        #expect(await shopper.sees(.pushNotifications) == asAGuest)
    }

    @Test("Two shoppers do not see each other's settings")
    func settingsAreNotShared() async {
        let shopper = Shopper(signedInAs: 1)
        await shopper.turn(.pushNotifications, true)

        shopper.signIn(asUserId: 2)
        #expect(await shopper.isOn(.pushNotifications) == false)

        shopper.signIn(asUserId: 1)
        #expect(await shopper.isOn(.pushNotifications) == true)
    }

    @Test("Signing in and back out again does not carry settings between the guest and the account")
    func guestAndAccountSettingsAreKeptApart() async {
        let shopper = Shopper()
        await shopper.turn(.pushNotifications, true)

        shopper.signIn(asUserId: 42)
        #expect(await shopper.isOn(.pushNotifications) == false)

        await shopper.turn(.bagChangesSection, false)
        shopper.signOut()

        #expect(await shopper.isOn(.pushNotifications) == true)
        #expect(await shopper.isOn(.bagChangesSection) == true)
    }
}
