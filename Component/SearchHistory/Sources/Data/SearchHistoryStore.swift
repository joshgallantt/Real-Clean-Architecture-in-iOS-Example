public import Session

@MainActor
public protocol SearchHistoryStore: Sendable {
    func getQueries(for session: Session) -> [String]
    func setQueries(_ queries: [String], for session: Session)
}
