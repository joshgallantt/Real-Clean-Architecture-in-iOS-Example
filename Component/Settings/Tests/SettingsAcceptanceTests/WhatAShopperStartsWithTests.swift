import Foundation
import Testing
import Settings

@MainActor
@Suite("What a shopper starts with")
struct WhatAShopperStartsWithTests {
    @Test("The user who is a guest starts at the app's defaults — push notifications off, what changed in the bag shown")
    func guestDefaults() async {
        let user = User()

        #expect(await user.isOn(.pushNotifications) == false)
        #expect(await user.isOn(.bagChangesSection) == true)
    }

    @Test("The user who has just signed in starts at the same defaults, including favorites")
    func signedInDefaults() async {
        let user = User(signedInAs: 42)

        #expect(await user.isOn(.pushNotifications) == false)
        #expect(await user.isOn(.bagChangesSection) == true)
        #expect(await user.isOn(.favoritesStockAlertsSection) == true)
    }

    @Test("The user who is a guest is not shown the favorites setting at all")
    func guestIsNotShownFavorites() async {
        let user = User()

        #expect(await user.isOn(.favoritesStockAlertsSection) == nil)
    }
}
