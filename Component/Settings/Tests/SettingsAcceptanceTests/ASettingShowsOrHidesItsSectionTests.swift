import Foundation
import Testing
import Settings

@MainActor
@Suite("A setting shows or hides its section")
struct ASettingShowsOrHidesItsSectionTests {
    @Test(
        "The user is shown a section until they turn it off",
        arguments: [SettingKey.bagChangesSection, .favoritesStockAlertsSection]
    )
    func shownUntilTurnedOff(_ key: SettingKey) async {
        let user = User(signedInAs: 42)
        #expect(await user.sees(key) == true)

        await user.turn(key, false)

        #expect(await user.sees(key) == false)
    }

    @Test("The user who turns one section off is still shown the other")
    func oneSectionAtATime() async {
        let user = User(signedInAs: 42)

        await user.turn(.bagChangesSection, false)

        #expect(await user.sees(.favoritesStockAlertsSection) == true)
    }

    @Test("The user who is a guest, and cannot turn the stock alerts off, is told they are shown")
    func guestIsToldTheDefault() async {
        let user = User()

        await user.turn(.favoritesStockAlertsSection, false)

        #expect(await user.sees(.favoritesStockAlertsSection) == true)
    }

    @Test("The user who turned a section off finds it still off when they come back")
    func stillOffAfterLeaving() async {
        let user = User(signedInAs: 42)
        await user.turn(.bagChangesSection, false)

        let returning = user.leaveAndComeBack()

        #expect(await returning.sees(.bagChangesSection) == false)
    }
}
