import Foundation
import Testing
import Settings

@MainActor
@Suite("The screen reacts the instant the session changes")
struct TheScreenReactsToSessionChangesTests {
    @Test("The user who signs in while the Settings screen is open sees Favorites appear immediately, already filled in")
    func signingInShowsFavoritesImmediately() async {
        let user = User(signedIn: false, settings: Settings([:]))
        await user.opensScreen()
        #expect(user.sectionsShown == ["Notifications", "Bag"])
        #expect(user.isOn(.favoritesStockAlertsSection) == nil)

        await user.signIn(settings: Settings([.favoritesStockAlertsSection: false]))

        #expect(user.sectionsShown == ["Notifications", "Bag", "Favorites"])
        #expect(user.isOn(.favoritesStockAlertsSection) == false)
    }

    @Test("The user who signs out while the Settings screen is open sees Favorites disappear immediately, and the rest switch to the guest's own settings")
    func signingOutHidesFavoritesImmediately() async {
        let user = User(signedIn: true, settings: Settings([.pushNotifications: true]))
        await user.opensScreen()
        #expect(user.sectionsShown == ["Notifications", "Bag", "Favorites"])

        await user.signOut(settings: Settings([.pushNotifications: false]))

        #expect(user.sectionsShown == ["Notifications", "Bag"])
        #expect(user.isOn(.favoritesStockAlertsSection) == nil)
        #expect(user.isOn(.pushNotifications) == false)
    }
}
