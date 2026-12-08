import Testing
import Tracking
import TrackingData

@MainActor
@Suite("A shopper who has not agreed to be tracked is not")
struct AskingFirstTests {
    @Test("The user is not reported on until they are asked, and what they did while waiting is reported, in order, if they agree")
    func agreeing() async {
        let user = User(hasSaid: .notDetermined, andWillSay: .granted)

        user.views("home")
        user.taps("retry", on: "home")
        #expect(user.events.isEmpty)

        await user.isAskedAboutTracking()

        #expect(user.events.map(\.name) == ["screen_view", "select_content"])
    }

    @Test("The user who says no is never reported on, before or after")
    func declining() async {
        let user = User(hasSaid: .notDetermined, andWillSay: .denied)

        user.views("home")
        await user.isAskedAboutTracking()
        user.taps("retry", on: "home")

        #expect(user.events.isEmpty)
    }
}
