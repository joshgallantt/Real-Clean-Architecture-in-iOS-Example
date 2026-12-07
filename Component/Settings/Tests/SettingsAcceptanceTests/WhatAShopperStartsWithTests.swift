import Foundation
import Testing
import Settings

@MainActor
@Suite("What a shopper starts with")
/// Evans, *Domain-Driven Design* (2003) — Ubiquitous Language: the tests are named in the shopper's
/// words, so a failure reads as a broken expectation rather than a broken method.
struct WhatAShopperStartsWithTests {
    // SettingsMenu-01: A guest's settings start at the app's defaults — push notifications off,
    // what changed in the bag shown.
    @Test("A guest's settings start at the app's defaults — push notifications off, what changed in the bag shown")
    func guestDefaults() async {
        let shopper = Shopper()

        #expect(await shopper.isOn(.pushNotifications) == false)
        #expect(await shopper.isOn(.bagChangesSection) == true)
    }

    // SettingsMenu-02: A newly signed-in shopper's settings start at the same defaults, including
    // the favorites setting.
    @Test("A newly signed-in shopper's settings start at the same defaults, including favorites")
    func signedInDefaults() async {
        let shopper = Shopper(signedInAs: 42)

        #expect(await shopper.isOn(.pushNotifications) == false)
        #expect(await shopper.isOn(.bagChangesSection) == true)
        #expect(await shopper.isOn(.favoritesStockAlertsSection) == true)
    }

    // A guest is not shown the favorites setting at all, which is why nothing above asks what it
    // is set to: there is no value to show somebody who is not offered the setting.
    @Test("A guest is not shown the favorites setting at all")
    func guestIsNotShownFavorites() async {
        let shopper = Shopper()

        #expect(await shopper.isOn(.favoritesStockAlertsSection) == nil)
    }
}
