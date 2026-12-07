import Foundation
import Testing
import Settings

@MainActor
@Suite("The screen reacts the instant the session changes")
/// Mirrors `Component/Settings`'s own "settings react the instant the session changes" — one layer
/// up: what the domain already switches immediately, the screen shows immediately, with no
/// navigation and no reopening.
struct TheScreenReactsToSessionChangesTests {
    // SettingsMenu-19: Signing in while the screen is open makes Favorites appear immediately,
    // already filled in with that account's own settings.
    @Test("Signing in while the screen is open makes Favorites appear immediately, already filled in")
    func signingInShowsFavoritesImmediately() async {
        let shopper = Shopper()
        await shopper.opensScreen()
        #expect(shopper.sectionsShown == ["Notifications", "Bag"])
        #expect(shopper.isOn(.favoritesStockAlertsSection) == nil)

        await shopper.signIn(settings: Settings([.favoritesStockAlertsSection: false]))

        #expect(shopper.sectionsShown == ["Notifications", "Bag", "Favorites"])
        #expect(shopper.isOn(.favoritesStockAlertsSection) == false)
    }

    // SettingsMenu-20: Signing out while the screen is open makes Favorites disappear immediately,
    // and the remaining rows switch to the guest's own settings.
    @Test("Signing out while the screen is open makes Favorites disappear immediately, and the rest switches to the guest's own settings")
    func signingOutHidesFavoritesImmediately() async {
        let shopper = Shopper(signedIn: true, settings: Settings([.pushNotifications: true]))
        await shopper.opensScreen()
        #expect(shopper.sectionsShown == ["Notifications", "Bag", "Favorites"])

        await shopper.signOut(settings: Settings([.pushNotifications: false]))

        #expect(shopper.sectionsShown == ["Notifications", "Bag"])
        #expect(shopper.isOn(.favoritesStockAlertsSection) == nil)
        #expect(shopper.isOn(.pushNotifications) == false)
    }
}
