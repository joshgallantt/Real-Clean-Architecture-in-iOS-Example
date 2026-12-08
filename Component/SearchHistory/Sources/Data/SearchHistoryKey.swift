public import Session

public struct SearchHistoryKey: Sendable {
    public let name: String

    public init(for session: Session) {
        switch session {
        case .guest: name = "searchHistory.guest"
        case .authenticated(let user): name = "searchHistory.\(user.id.rawValue)"
        }
    }
}
