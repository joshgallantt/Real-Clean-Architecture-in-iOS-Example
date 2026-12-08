import Foundation
import Testing
import Settings

@MainActor
@Suite("Settings kept by an older build")
struct SettingsFromAnOlderBuildTests {
    @Test("The user whose settings were kept by an older build keeps the ones this build still has, and the rest are passed over")
    func withdrawnSettingsArePassedOver() async throws {
        let directory = URL.newTemporaryDirectory
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try """
        {
          "values": {
            "pushNotifications": true,
            "bagOutOfStockNotice": false,
            "bagPriceIncreases": false,
            "bagPriceDecreases": false,
            "favoritesWaitlistSection": false,
            "favoritesBackInStockSection": false
          }
        }
        """.write(to: directory.appending(path: "42.json"), atomically: true, encoding: .utf8)

        let user = User(in: directory, signedInAs: 42)

        #expect(await user.isOn(.pushNotifications) == true)
        #expect(await user.isOn(.bagChangesSection) == true)
        #expect(await user.isOn(.favoritesStockAlertsSection) == true)
    }
}
