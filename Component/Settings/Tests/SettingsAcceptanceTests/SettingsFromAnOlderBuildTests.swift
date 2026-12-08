import Testing
import Settings

@MainActor
@Suite("Settings kept by an older build")
struct SettingsFromAnOlderBuildTests {
    @Test("The user whose settings were kept by an older build keeps the ones this build still has, and the rest are passed over")
    func withdrawnSettingsArePassedOver() async throws {
        let user = try User(keptByAnOlderBuild: """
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
        """, signedInAs: 42)

        #expect(await user.isOn(.pushNotifications) == true)
        #expect(await user.isOn(.bagChangesSection) == true)
        #expect(await user.isOn(.favoritesStockAlertsSection) == true)
    }
}
