import Foundation
public import Session

public struct UserDefaultsSearchHistoryStore: SearchHistoryStore {
    public init() {}

    public func getQueries(for session: Session) -> [String] {
        UserDefaults.standard.stringArray(forKey: SearchHistoryKey(for: session).name) ?? []
    }

    public func setQueries(_ queries: [String], for session: Session) {
        UserDefaults.standard.set(queries, forKey: SearchHistoryKey(for: session).name)
    }
}
