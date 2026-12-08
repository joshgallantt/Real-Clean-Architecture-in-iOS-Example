import Foundation
import ProductTestSupport
import Testing
import StockAlert

@MainActor
@Suite("Asking for a stock alert")
struct AskingForAStockAlertTests {
    @Test("The user asks to be told about something, and the bell says they did")
    func asks() async {
        let user = User(signedInAs: 42)
        await user.watchTheBell(onProductId: 1)

        await user.setAlert(productId: 1)

        #expect(user.bellIsOn[pid(1)] == true)
    }

    @Test("The user who has asked about nothing is waiting on nothing")
    func nothingAskedYet() async {
        let user = User(signedInAs: 42)
        await user.watchTheBell(onProductId: 1)

        #expect(user.bellIsOn[pid(1)] == false)
    }

    @Test("The user who asks twice has one alert — nobody wants telling twice")
    func askingTwice() async {
        let user = User(signedInAs: 42)
        await user.watchTheBell(onProductId: 1)

        await user.setAlert(productId: 1)
        await user.setAlert(productId: 1)

        #expect(user.bellIsOn[pid(1)] == true)
        #expect(user.stockAlerts.itemCount == 1)
    }

    @Test("The user who turns an alert off no longer has it")
    func turnsItOff() async {
        let user = User(signedInAs: 42)
        await user.watchTheBell(onProductId: 1)
        await user.setAlert(productId: 1)

        await user.clearAlert(productId: 1)

        #expect(user.bellIsOn[pid(1)] == false)
    }

    @Test("The user who turns off an alert they never set changes nothing, and is not given an error")
    func turningOffWhatWasNeverSet() async {
        let user = User(signedInAs: 42)
        await user.watchTheBell(onProductId: 1)
        await user.setAlert(productId: 1)

        #expect(await user.clearAlert(productId: 99).failure == nil)
        #expect(user.bellIsOn[pid(1)] == true)
    }

    @Test("The user sees the bell on one product ignore what they do with others")
    func theBellFollowsOneProduct() async {
        let user = User(signedInAs: 42)
        await user.watchTheBell(onProductId: 7)
        await user.setAlert(productId: 7)

        await user.setAlert(productId: 99)
        await user.clearAlert(productId: 99)

        #expect(user.bellIsOn[pid(7)] == true)
    }

    @Test("The user still has their alerts when they come back")
    func survivesLeaving() async {
        let user = User(signedInAs: 42)
        await user.setAlert(productId: 1)

        let returning = await user.leaveAndComeBack()
        await returning.watchTheBell(onProductId: 1)

        #expect(returning.bellIsOn[pid(1)] == true)
    }

    @Test("The user whose alerts were kept in the first shape they were written in has them carried forward, and only once")
    func carriesTheOldListForward() async throws {
        let legacy = URL.newTemporaryDirectory
        try FileManager.default.createDirectory(at: legacy, withIntermediateDirectories: true)
        try Data(#"[{"productId":1,"dateAsked":0}]"#.utf8).write(to: legacy.appending(path: "42.json"))

        let user = await User(legacyDirectory: legacy, signedInAs: 42).opensTheApp()

        #expect(user.stockAlerts.contains(productId: pid(1)))
        #expect(!FileManager.default.fileExists(atPath: legacy.appending(path: "42.json").path()))
        #expect(await user.leaveAndComeBack().stockAlerts.contains(productId: pid(1)))
    }
}
