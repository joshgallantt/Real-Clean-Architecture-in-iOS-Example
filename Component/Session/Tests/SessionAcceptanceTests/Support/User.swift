import Foundation
import Session
import SessionData
import SessionDI
import TestClock

@MainActor
final class User {
    private let vault: InMemorySessionVault
    private let accounts: InMemoryUserStore
    private let tokenLifetime: TimeInterval
    private let di: SessionDI
    private let clock = TestClock()

    private(set) var session: Session

    convenience init(staysSignedInFor tokenLifetime: TimeInterval) {
        self.init(keeping: InMemorySessionVault(), accounts: InMemoryUserStore(), staysSignedInFor: tokenLifetime)
    }

    private init(keeping vault: InMemorySessionVault, accounts: InMemoryUserStore, staysSignedInFor tokenLifetime: TimeInterval) {
        self.vault = vault
        self.accounts = accounts
        self.tokenLifetime = tokenLifetime
        self.di = SessionDI(
            sessionStore: DefaultSessionStore(vault: vault, clock: clock),
            authClient: FakeAuthClient(userStore: accounts, tokenLifetime: tokenLifetime)
        )
        self.session = di.checkSessionUseCase()
    }

    var isSignedIn: Bool { session.isLoggedIn }

    var nameOnScreen: String? { session.user?.name.full }

    @discardableResult
    func createAdasAccount() async -> Result<Void, CreateAccountError> {
        await createAccount(firstName: "Ada", lastName: "Lovelace", email: "ada@example.com", password: "hunter2")
    }

    @discardableResult
    func createAccount(
        firstName: String,
        lastName: String?,
        email: String,
        password: String
    ) async -> Result<Void, CreateAccountError> {
        let outcome = await di.createAccountUseCase(
            name: PersonName(first: firstName, last: lastName),
            email: Email(email),
            password: Password(password)
        )
        await looksAtWhoIsSignedIn()
        return outcome
    }

    @discardableResult
    func logIn(email: String, password: String) async -> Result<Void, LoginError> {
        let outcome = await di.loginUseCase(email: Email(email), password: Password(password))
        await looksAtWhoIsSignedIn()
        return outcome
    }

    func logOut() async {
        await di.logoutUseCase()
        await looksAtWhoIsSignedIn()
    }

    func leaveAndComeBack() -> User {
        User(keeping: vault, accounts: accounts, staysSignedInFor: tokenLifetime)
    }

    func staysUntilTheSignInRunsOut() async {
        await clock.sleepBegins()
        await clock.advance(by: .seconds(tokenLifetime))
        for await session in di.observeSessionUseCase() where !session.isLoggedIn {
            self.session = session
            return
        }
    }

    private func looksAtWhoIsSignedIn() async {
        for await session in di.observeSessionUseCase() {
            self.session = session
            return
        }
    }
}

extension TimeInterval {
    static let aWeek: TimeInterval = 60 * 60 * 24 * 7
    static let alreadyOver: TimeInterval = -1
}

extension Result where Success == Void, Failure: Equatable {
    var failure: Failure? { if case .failure(let error) = self { error } else { nil } }
}
