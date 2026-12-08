public import Session

public struct BagKey: Sendable {
    public let name: String

    public init(for session: Session) {
        switch session {
        case .guest: name = "bag.guest"
        case .authenticated(let user): name = "bag.\(user.id.rawValue)"
        }
    }
}
