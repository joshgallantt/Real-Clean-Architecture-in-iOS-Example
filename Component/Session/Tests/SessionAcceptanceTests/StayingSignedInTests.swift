import Foundation
import Testing
import Session

@MainActor
@Suite("Staying signed in")
struct StayingSignedInTests {
    @Test("The user who has never signed in is a guest")
    func neverSignedIn() {
        #expect(!User(staysSignedInFor: .aWeek).isSignedIn)
    }

    @Test("The user who signed in is still signed in the next time they open the app")
    func survivesRelaunch() async {
        let user = User(staysSignedInFor: .aWeek)
        await user.createAdasAccount()

        let returning = user.leaveAndComeBack()

        #expect(returning.isSignedIn)
        #expect(returning.nameOnScreen == "Ada Lovelace")
    }

    @Test("The user away longer than they stay signed in comes back a guest")
    func signInExpires() async {
        let user = User(staysSignedInFor: .alreadyOver)
        await user.createAdasAccount()

        let returning = user.leaveAndComeBack()

        #expect(!returning.isSignedIn)
    }

    @Test("The user whose sign-in runs out while the app is open becomes a guest there and then")
    func signInRunsOutWhileOpen() async {
        let user = User(staysSignedInFor: .aWeek)
        await user.createAdasAccount()

        await user.staysUntilTheSignInRunsOut()

        #expect(!user.isSignedIn)
    }

    @Test("The user whose sign-in expired has it forgotten, not left on the device to be tried again")
    func expiredSignInIsForgotten() async {
        let user = User(staysSignedInFor: .alreadyOver)
        await user.createAdasAccount()

        _ = user.leaveAndComeBack()

        #expect(!user.leaveAndComeBack().isSignedIn)
    }

    @Test("The user who signs out is a guest at once, and still a guest next launch")
    func signingOut() async {
        let user = User(staysSignedInFor: .aWeek)
        await user.createAdasAccount()

        await user.logOut()

        #expect(!user.isSignedIn)
        #expect(!user.leaveAndComeBack().isSignedIn)
    }

    @Test("The user who signs in as somebody else replaces who was signed in rather than adding one")
    func signingInAsSomebodyElse() async {
        let user = User(staysSignedInFor: .aWeek)
        await user.createAccount(firstName: "Ada", lastName: "Lovelace", email: "ada@example.com", password: "hunter2")
        await user.logOut()
        await user.createAccount(firstName: "Grace", lastName: "Lovelace", email: "grace@example.com", password: "hunter2")

        await user.logOut()
        await user.logIn(email: "ada@example.com", password: "hunter2")

        #expect(user.nameOnScreen == "Ada Lovelace")

        await user.logIn(email: "grace@example.com", password: "hunter2")
        #expect(user.nameOnScreen == "Grace Lovelace")
    }

    @Test("The user is the same user on every device they sign in on")
    func sameShopperEveryTime() async {
        let firstDevice = User(staysSignedInFor: .aWeek)
        await firstDevice.createAccount(
            firstName: "Ada",
            lastName: "Lovelace",
            email: "ada@example.com",
            password: "hunter2"
        )
        let idHere = firstDevice.session.user?.id

        let secondDevice = firstDevice.leaveAndComeBack()
        await secondDevice.logOut()
        await secondDevice.logIn(email: "ada@example.com", password: "hunter2")

        #expect(secondDevice.session.user?.id == idHere)
    }
}
