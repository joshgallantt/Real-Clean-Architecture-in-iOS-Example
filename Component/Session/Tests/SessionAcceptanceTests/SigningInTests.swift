import Foundation
import Testing
import Session

@MainActor
@Suite("Signing in")
struct SigningInTests {
    @Test("The user signs in with the account they made")
    func signsIn() async {
        let user = User(staysSignedInFor: .aWeek)
        await user.createAccount(firstName: "Ada", lastName: "Lovelace", email: "ada@example.com", password: "hunter2")
        await user.logOut()

        await user.logIn(email: "ada@example.com", password: "hunter2")

        #expect(user.isSignedIn)
        #expect(user.nameOnScreen == "Ada Lovelace")
    }

    @Test("The user who gives the wrong password is not signed in")
    func wrongPassword() async {
        let user = User(staysSignedInFor: .aWeek)
        await user.createAccount(firstName: "Ada", lastName: "Lovelace", email: "ada@example.com", password: "hunter2")
        await user.logOut()

        let outcome = await user.logIn(email: "ada@example.com", password: "hunter3")

        #expect(outcome.failure == .invalidCredentials)
        #expect(!user.isSignedIn)
    }

    @Test("The user who gives an address with no account behind it is not signed in")
    func unknownAddress() async {
        let user = User(staysSignedInFor: .aWeek)

        let outcome = await user.logIn(email: "nobody@example.com", password: "hunter2")

        #expect(outcome.failure == .invalidCredentials)
        #expect(!user.isSignedIn)
    }

    @Test("The user still mid-way through typing is told what is wrong, not refused by the shop")
    func halfTyped() async {
        let user = User(staysSignedInFor: .aWeek)

        #expect(await user.logIn(email: "ada@", password: "hunter2").failure == .invalidEmail)
        #expect(await user.logIn(email: "ada@example.com", password: "abc").failure == .invalidPassword)
    }

    @Test("The user signing in has the address checked before the password, so they fix one thing at a time")
    func addressFirst() async {
        let user = User(staysSignedInFor: .aWeek)

        #expect(await user.logIn(email: "nope", password: "x").failure == .invalidEmail)
    }
}
