import Foundation
import Testing
import Settings

@MainActor
@Suite("The favorites setting belongs to somebody")
struct TheFavoritesSettingsBelongToSomebodyTests {
    @Test(
        "The user who is a guest is asked to sign in rather than quietly having a favorites setting ignored",
        arguments: [SettingKey.favoritesStockAlertsSection]
    )
    func guestIsAskedToSignIn(_ key: SettingKey) async {
        let user = User()

        let outcome = await user.turn(key, false)

        #expect(outcome.failure == .unauthenticated)
        #expect(await user.isOn(key) == nil)
    }

    @Test("The user who signs in after being refused can now change the setting they were after")
    func signingInThenChanging() async {
        let user = User()
        #expect(await user.turn(.favoritesStockAlertsSection, false).failure == .unauthenticated)

        user.signIn(asUserId: 42)

        #expect(await user.turn(.favoritesStockAlertsSection, false).failure == nil)
        #expect(await user.isOn(.favoritesStockAlertsSection) == false)
    }

    @Test("The user who signs back out is refused the favorites setting again")
    func signingOutRefusesAgain() async {
        let user = User(signedInAs: 42)
        await user.turn(.favoritesStockAlertsSection, false)

        user.signOut()

        #expect(await user.turn(.favoritesStockAlertsSection, true).failure == .unauthenticated)
    }
}
