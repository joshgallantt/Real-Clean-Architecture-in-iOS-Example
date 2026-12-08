import Foundation
import Testing
import Settings

@MainActor
@Suite("Turning a toggle")
struct TurningAToggleTests {
    @Test("The user who turns a toggle has it written through immediately — no separate save step")
    func togglingWritesThroughImmediately() async {
        let user = User(signedIn: false, settings: Settings([:]))
        await user.opensScreen()

        user.toggles(.pushNotifications, to: true)
        await user.settle()

        #expect(user.isOn(.pushNotifications) == true)
    }

    @Test("The user who turns one toggle leaves every other row exactly as it was")
    func togglingOneLeavesTheRest() async {
        let user = User(signedIn: true, settings: Settings([:]))
        await user.opensScreen()
        let others = SettingKey.allCases.filter { $0 != .bagChangesSection }
        let before = others.map { user.isOn($0) }

        user.toggles(.bagChangesSection, to: false)
        await user.settle()

        #expect(others.map { user.isOn($0) } == before)
        #expect(user.isOn(.bagChangesSection) == false)
    }
}
