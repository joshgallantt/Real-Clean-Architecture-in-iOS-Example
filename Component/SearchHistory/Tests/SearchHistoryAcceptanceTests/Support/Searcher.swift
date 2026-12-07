import Broadcast
import Foundation
import Product
import SearchHistory
import SearchHistoryData
import SearchHistoryDI
import Session
import SessionTestSupport

@MainActor
final class Searcher {
    private let defaults: UserDefaults
    private let sessions: MainBroadcast<Session>
    private let di: SearchHistoryDI

    init(sharing defaults: UserDefaults = .newSuite, signedInAs userId: Int? = nil) {
        self.defaults = defaults
        self.sessions = MainBroadcast(Self.session(forUserId: userId))
        self.di = SearchHistoryDI(
            store: UserDefaultsSearchHistoryStore(defaults: defaults),
            getSession: StubGetSessionUseCase(sessions: sessions)
        )
    }

    var recentSearches: [String] {
        di.getSearchHistoryUseCase().terms.map(\.text)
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

    func leaveAndComeBack() -> Searcher {
        Searcher(sharing: defaults, signedInAs: signedInUserId)
    }

    private var signedInUserId: Int? {
        if case .authenticated(let user) = sessions.value { return user.id.rawValue }
        return nil
    }

    private static func session(forUserId userId: Int?) -> Session {
        guard let userId else { return .guest }
        return .authenticated(
            User(
                id: UserID(rawValue: userId),
                email: Email("shopper@example.com"),
                name: PersonName(first: "Ada", last: nil)
            )
        )
    }
}

extension UserDefaults {
    static var newSuite: UserDefaults { UserDefaults(suiteName: UUID().uuidString)! }
}
