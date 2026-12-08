import Foundation
import ProductTestSupport
import Testing
import StockAlert

@MainActor
@Suite("When a stock alert cannot be kept")
struct WhenAStockAlertCannotBeKeptTests {
    @Test("The user is told when an alert could not be written down, rather than having it quietly forgotten")
    func settingFails() async throws {
        let user = User(in: try .unwritableDirectory(), signedInAs: 42)

        #expect(await user.setAlert(productId: 1).failure == .unavailable)
    }

    @Test("The user does not see the bell light up for an alert nobody recorded")
    func theBellDoesNotPretend() async throws {
        let user = User(in: try .unwritableDirectory(), signedInAs: 42)
        await user.watchTheBell(onProductId: 1)

        await user.setAlert(productId: 1)

        #expect(user.bellIsOn[pid(1)] == false)
    }

    @Test("The user gets different answers for not being signed in and for an alert that cannot be kept")
    func differentAnswers() async throws {
        let guest = User(in: try .unwritableDirectory())
        let user = User(in: try .unwritableDirectory(), signedInAs: 42)

        #expect(await guest.setAlert(productId: 1).failure == .unauthenticated)
        #expect(await user.setAlert(productId: 1).failure == .unavailable)
    }
}
