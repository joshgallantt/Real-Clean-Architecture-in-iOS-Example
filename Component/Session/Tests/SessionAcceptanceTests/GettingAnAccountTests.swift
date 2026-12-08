import Foundation
import Testing
import Session

@MainActor
@Suite("Getting an account")
struct GettingAnAccountTests {
    @Test("The user signs up and is signed in straight away, without signing in again")
    func signsUp() async {
        let user = User(staysSignedInFor: .aWeek)

        await user.createAdasAccount()

        #expect(user.isSignedIn)
        #expect(user.nameOnScreen == "Ada Lovelace")
    }

    @Test("The user who has one name is taken as they are")
    func oneName() async {
        let user = User(staysSignedInFor: .aWeek)

        let outcome = await user.createAccount(
            firstName: "Prince",
            lastName: nil,
            email: "ada@example.com",
            password: "hunter2"
        )

        #expect(outcome.failure == nil)
        #expect(user.nameOnScreen == "Prince")
    }

    @Test("The user who leaves the last name blank has none, not an empty one trailing them around")
    func blankLastName() async {
        let user = User(staysSignedInFor: .aWeek)

        await user.createAccount(firstName: "Prince", lastName: "   ", email: "ada@example.com", password: "hunter2")

        #expect(user.nameOnScreen == "Prince")
    }

    @Test("The user who gives no first name is asked for one")
    func noFirstName() async {
        let user = User(staysSignedInFor: .aWeek)

        let outcome = await user.createAccount(
            firstName: " ",
            lastName: "Lovelace",
            email: "ada@example.com",
            password: "hunter2"
        )

        #expect(outcome.failure == .nameIsMissing)
        #expect(!user.isSignedIn)
    }

    @Test(
        "The user who signs up with something that is not an address is refused, and told which thing is wrong",
        arguments: ["", "ada", "ada@", "@example.com", "ada@example", "ada @example.com", "ada@example..com"]
    )
    func notAnAddress(_ typed: String) async {
        let user = User(staysSignedInFor: .aWeek)

        let outcome = await user.createAccount(
            firstName: "Ada",
            lastName: "Lovelace",
            email: typed,
            password: "hunter2"
        )

        #expect(outcome.failure == .invalidEmail)
    }

    @Test("The user who signs up with an ordinary address is accepted", arguments: ["ada@example.com", "ada.b+tag@sub.example.co.uk"])
    func ordinaryAddress(_ typed: String) async {
        let user = User(staysSignedInFor: .aWeek)

        let outcome = await user.createAccount(firstName: "Ada", lastName: "Lovelace", email: typed, password: "hunter2")

        #expect(outcome.failure == nil)
    }

    @Test("The user who signs up with a password too short to be one is refused")
    func shortPassword() async {
        let user = User(staysSignedInFor: .aWeek)

        let outcome = await user.createAccount(
            firstName: "Ada",
            lastName: "Lovelace",
            email: "ada@example.com",
            password: "abc"
        )

        #expect(outcome.failure == .invalidPassword)
    }

    @Test("The user can sign up with a passphrase, because spaces in a password are their business")
    func passphrase() async {
        let user = User(staysSignedInFor: .aWeek)

        let outcome = await user.createAccount(
            firstName: "Ada",
            lastName: "Lovelace",
            email: "ada@example.com",
            password: "correct horse battery"
        )

        #expect(outcome.failure == nil)
    }

    @Test("The user signing up is told one thing at a time, starting with their name")
    func oneThingAtATime() async {
        let user = User(staysSignedInFor: .aWeek)

        let everythingWrong = await user.createAccount(firstName: "", lastName: "Lovelace", email: "nope", password: "x")

        #expect(everythingWrong.failure == .nameIsMissing)

        let nameFixed = await user.createAccount(firstName: "Ada", lastName: "Lovelace", email: "nope", password: "x")
        #expect(nameFixed.failure == .invalidEmail)

        let emailFixed = await user.createAccount(
            firstName: "Ada",
            lastName: "Lovelace",
            email: "ada@example.com",
            password: "x"
        )
        #expect(emailFixed.failure == .invalidPassword)
    }

    @Test("The user who signs up with an address that already has an account is told so plainly")
    func addressAlreadyUsed() async {
        let user = User(staysSignedInFor: .aWeek)
        await user.createAccount(firstName: "Ada", lastName: "Lovelace", email: "ada@example.com", password: "hunter2")

        let again = await user.leaveAndComeBack().createAccount(
            firstName: "Ada",
            lastName: "Lovelace",
            email: "ada@example.com",
            password: "hunter2"
        )

        #expect(again.failure == .emailAlreadyInUse)
    }
}
