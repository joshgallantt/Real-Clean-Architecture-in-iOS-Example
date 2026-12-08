import Foundation
import Session
import SessionData
import SessionDI
import TestClock

@MainActor
final class Account {
    private let defaults: UserDefaults
    private let tokenLifetime: TimeInterval
    private let di: SessionDI
    private let clock = TestClock()

    private(set) var session: Session

    init(sharing defaults: UserDefaults = .newSuite, staysSignedInFor tokenLifetime: TimeInterval = .aWeek) {
        self.defaults = defaults
        self.tokenLifetime = tokenLifetime
        self.di = SessionDI(
            sessionStore: DefaultSessionStore(vault: UserDefaultsSessionVault(defaults: defaults), clock: clock),
            authClient: FakeAuthClient(
                userStore: UserDefaultsUserStore(defaults: defaults),
                tokenLifetime: tokenLifetime
            )
        )
        self.session = di.getSessionUseCase()
    }

    var isSignedIn: Bool { session.isLoggedIn }

    var nameOnScreen: String? { session.user?.name.full }

    @discardableResult
    func createAccount(
        firstName: String = "Ada",
        lastName: String? = "Lovelace",
        email: String = "ada@example.com",
        password: String = "hunter2"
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
    func logIn(email: String = "ada@example.com", password: String = "hunter2") async -> Result<Void, LoginError> {
        let outcome = await di.loginUseCase(email: Email(email), password: Password(password))
        await looksAtWhoIsSignedIn()
        return outcome
    }

    func logOut() async {
        await di.logoutUseCase()
        await looksAtWhoIsSignedIn()
    }

    func leaveAndComeBack(staysSignedInFor tokenLifetime: TimeInterval? = nil) -> Account {
        Account(sharing: defaults, staysSignedInFor: tokenLifetime ?? self.tokenLifetime)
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

extension UserDefaults {
    static var newSuite: UserDefaults { UserDefaults(suiteName: UUID().uuidString)! }
}

extension TimeInterval {
    static let aWeek: TimeInterval = 60 * 60 * 24 * 7
    static let alreadyOver: TimeInterval = -1
}

extension Result where Success == Void, Failure: Equatable {
    var failure: Failure? { if case .failure(let error) = self { error } else { nil } }
}
