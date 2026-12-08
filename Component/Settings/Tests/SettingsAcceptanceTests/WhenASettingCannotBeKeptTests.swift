import Foundation
import Testing
import Settings

@MainActor
@Suite("When a setting cannot be kept")
struct WhenASettingCannotBeKeptTests {
    @Test("The user is told when a change could not be written, rather than having it quietly forgotten")
    func changeFails() async throws {
        let user = User(in: try .unwritableDirectory())

        #expect(await user.turn(.pushNotifications, true).failure == .unavailable)
    }

    @Test("The user does not see a setting that could not be kept as though it was changed")
    func theSettingDoesNotPretend() async throws {
        let user = User(in: try .unwritableDirectory())

        await user.turn(.pushNotifications, true)

        #expect(await user.isOn(.pushNotifications) == false)
    }

    @Test("The user gets different answers for not being signed in and for a setting that cannot be saved")
    func differentAnswers() async throws {
        let guest = User(in: try .unwritableDirectory())
        let user = User(in: try .unwritableDirectory(), signedInAs: 42)

        #expect(await guest.turn(.favoritesStockAlertsSection, false).failure == .unauthenticated)
        #expect(await user.turn(.pushNotifications, true).failure == .unavailable)
    }
}
