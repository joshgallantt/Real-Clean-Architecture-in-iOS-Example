import Foundation
import ProductTestSupport
import Testing
import StockAlert

@MainActor
@Suite("Somebody has to be told")
struct SomebodyHasToBeToldTests {
    @Test("The user who is a guest is asked to sign in rather than quietly promised nothing")
    func guestIsAskedToSignIn() async {
        let user = User()

        #expect(await user.setAlert(productId: 1).failure == .unauthenticated)
    }

    @Test("The user who is a guest cannot turn an alert off either, having never set one")
    func guestCannotTurnOneOff() async {
        let user = User()

        #expect(await user.clearAlert(productId: 1).failure == .unauthenticated)
    }

    @Test("The user who signs in after being asked gets the alert they were after")
    func signingInThenAsking() async {
        let user = User()
        #expect(await user.setAlert(productId: 1).failure == .unauthenticated)

        await user.signIn(asUserId: 42)
        await user.watchTheBell(onProductId: 1)

        #expect(await user.setAlert(productId: 1).failure == nil)
        #expect(user.bellIsOn[pid(1)] == true)
    }

    @Test("The user does not have another user's alerts")
    func alertsAreNotShared() async {
        let user = User(signedInAs: 1)
        await user.watchTheBell(onProductId: 7)
        await user.setAlert(productId: 7)

        await user.signIn(asUserId: 2)

        #expect(user.bellIsOn[pid(7)] == false)

        await user.signIn(asUserId: 1)
        #expect(user.bellIsOn[pid(7)] == true)
    }

    @Test("The user who signs out while an alert is still being written leaves nobody waiting on it")
    func signingOutWhileAnAlertIsBeingWritten() async {
        let user = User(signedInAs: 42)
        await user.watchTheBell(onProductId: 1)
        let setting = await user.startsSettingAnAlertWhileTheDiskIsSlow(productId: 1)

        await user.signOut()
        await user.theDiskFinishes(setting)

        #expect(user.bellIsOn[pid(1)] == false)
    }

    @Test("The user who signs out leaves nobody waiting on anything")
    func signingOutClearsIt() async {
        let user = User(signedInAs: 42)
        await user.watchTheBell(onProductId: 1)
        await user.setAlert(productId: 1)

        await user.signOut()

        #expect(user.bellIsOn[pid(1)] == false)
    }
}
