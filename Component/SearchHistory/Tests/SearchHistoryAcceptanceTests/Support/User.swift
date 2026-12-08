import Broadcast
import Foundation
import Product
import SearchHistory
import SearchHistoryData
import SearchHistoryDI
import Session
import SessionTestSupport

@MainActor
final class User {
    private let store: InMemorySearchHistoryStore
    private let sessions: MainBroadcast<Session>
    private let di: SearchHistoryDI

    convenience init(signedInAs userId: Int?) {
        self.init(keeping: InMemorySearchHistoryStore(), signedInAs: userId)
    }

    static func guest() -> User {
        User(signedInAs: nil)
    }

    private init(keeping store: InMemorySearchHistoryStore, signedInAs userId: Int?) {
        self.store = store
        self.sessions = MainBroadcast(Self.session(forUserId: userId))
        self.di = SearchHistoryDI(
            store: store,
            checkSession: StubCheckSessionUseCase(sessions: sessions)
        )
    }

    var recentSearches: [String] {
        di.viewSearchHistoryUseCase().terms.map(\.text)
    }

    func search(for typed: String) {
        guard let term = SearchTerm(typed) else { return }
        di.recordSearchUseCase(term)
    }

    func clearHistory() {
        di.clearSearchHistoryUseCase()
    }

    func signIn(asUserId userId: Int) {
        sessions.send(Self.session(forUserId: userId))
    }

    func signOut() {
        sessions.send(.guest)
    }

    func leaveAndComeBack() -> User {
        User(keeping: store, signedInAs: signedInUserId)
    }

    private var signedInUserId: Int? {
        if case .authenticated(let signedIn) = sessions.value { return signedIn.id.rawValue }
        return nil
    }

    private static func session(forUserId userId: Int?) -> Session {
        guard let userId else { return .guest }
        return .authenticated(
            .init(
                id: UserID(rawValue: userId),
                email: Email("shopper@example.com"),
                name: PersonName(first: "Ada", last: nil)
            )
        )
    }
}