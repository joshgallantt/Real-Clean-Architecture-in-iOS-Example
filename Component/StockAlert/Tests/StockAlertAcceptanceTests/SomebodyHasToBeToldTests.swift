import Foundation
import ProductTestSupport
import Testing
import StockAlert

@MainActor
@Suite("Somebody has to be told")
struct SomebodyHasToBeToldTests {
    @Test("A guest is asked to sign in rather than quietly promised nothing")
    func guestIsAskedToSignIn() async {
        let shopper = Shopper()

        #expect(await shopper.setAlert(productId: 1).failure == .unauthenticated)
    }

    @Test("A guest cannot turn an alert off either, having never set one")
    func guestCannotTurnOneOff() async {
        let shopper = Shopper()

        #expect(await shopper.clearAlert(productId: 1).failure == .unauthenticated)
    }

    @Test("Signing in after being asked, the shopper gets what they were after")
    func signingInThenAsking() async {
        let shopper = Shopper()
        #expect(await shopper.setAlert(productId: 1).failure == .unauthenticated)

        await shopper.signIn(asUserId: 42)
        await shopper.watchTheBell(onProductId: 1)

        #expect(await shopper.setAlert(productId: 1).failure == nil)
        #expect(shopper.bellIsOn[pid(1)] == true)
    }

    @Test("Two shoppers do not have each other's alerts")
    func alertsAreNotShared() async {
        let shopper = Shopper(signedInAs: 1)
        await shopper.watchTheBell(onProductId: 7)
        await shopper.setAlert(productId: 7)

        await shopper.signIn(asUserId: 2)

        #expect(shopper.bellIsOn[pid(7)] == false)

        await shopper.signIn(asUserId: 1)
        #expect(shopper.bellIsOn[pid(7)] == true)
    }

    @Test("The user who signs out while an alert is still being written leaves nobody waiting on it")
    func signingOutWhileAnAlertIsBeingWritten() async {
        let shopper = Shopper(signedInAs: 42)
        await shopper.watchTheBell(onProductId: 1)
        let setting = await shopper.startsSettingAnAlertWhileTheDiskIsSlow(productId: 1)

        await shopper.signOut()
        await shopper.theDiskFinishes(setting)

        #expect(shopper.bellIsOn[pid(1)] == false)
    }

    @Test("Signing out leaves nobody waiting on anything")
    func signingOutClearsIt() async {
        let shopper = Shopper(signedInAs: 42)
        await shopper.watchTheBell(onProductId: 1)
        await shopper.setAlert(productId: 1)

        await shopper.signOut()

        #expect(shopper.bellIsOn[pid(1)] == false)
    }
}
