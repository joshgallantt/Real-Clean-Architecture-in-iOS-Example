import SearchHistoryData
import Session

@MainActor
final class InMemorySearchHistoryStore: SearchHistoryStore {
    private var queries: [String: [String]] = [:]

    func getQueries(for session: Session) -> [String] {
        queries[SearchHistoryKey(for: session).name] ?? []
    }

    func setQueries(_ queries: [String], for session: Session) {
        self.queries[SearchHistoryKey(for: session).name] = queries
    }
}
