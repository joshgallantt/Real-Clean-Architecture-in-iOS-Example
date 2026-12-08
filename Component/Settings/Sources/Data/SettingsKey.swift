public import Session

public struct SettingsKey: Sendable {
    public let name: String

    public init(for session: Session) {
        switch session {
        case .guest: name = "settings.guest"
        case .authenticated(let user): name = "settings.\(user.id.rawValue)"
        }
    }
}
