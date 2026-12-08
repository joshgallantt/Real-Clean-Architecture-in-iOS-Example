import Foundation
import Testing
import Settings

@MainActor
@Suite("Opening Settings")
struct OpeningSettingsTests {
    @Test("The user who opens Settings as a guest sees Notifications and Bag, in that order, and never sees Favorites")
    func guestSeesNotificationsAndBagOnly() async {
        let user = User(signedIn: false, settings: Settings([:]))

        await user.opensScreen()

        #expect(user.sectionsShown == ["Notifications", "Bag"])
    }

    @Test("The user who opens Settings signed in sees Notifications, Bag and Favorites, in that order")
    func signedInSeesAllThreeSections() async {
        let user = User(signedIn: true, settings: Settings([:]))

        await user.opensScreen()

        #expect(user.sectionsShown == ["Notifications", "Bag", "Favorites"])
    }

    @Test("The user sees every Settings row worded for them, and showing its current value")
    func rowsAreWordedAndCurrent() async {
        let user = User(
            signedIn: true,
            settings: Settings([.pushNotifications: true, .bagChangesSection: false])
        )

        await user.opensScreen()

        #expect(user.rowsShown(in: "Notifications") == ["Push Notifications"])
        #expect(user.rowsShown(in: "Bag") == ["Show Changes Since You Last Viewed"])
        #expect(user.rowsShown(in: "Favorites") == ["Show Stock Alerts"])
        #expect(user.isOn(.pushNotifications) == true)
        #expect(user.isOn(.bagChangesSection) == false)
    }
}
