import Foundation
import Product
public import SearchHistory
public import Session

@MainActor
public final class DefaultSearchHistoryRepository: SearchHistoryRepository {
    private let store: SearchHistoryStore
    private let session: @MainActor () -> Session

    public init(store: SearchHistoryStore, session: @escaping @MainActor () -> Session) {
        self.store = store
        self.session = session
    }

    public func history() -> SearchHistory {
        SearchHistory(terms: store.getQueries(for: session()).compactMap(SearchTerm.init))
    }

    public func save(_ history: SearchHistory) {
        store.setQueries(history.terms.map(\.text), for: session())
    }
}
