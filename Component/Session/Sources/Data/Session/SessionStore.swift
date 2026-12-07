public import Session

@MainActor
public protocol SessionStore: AnyObject, Sendable {
    var session: Session { get }
    func sessionValues() -> AsyncStream<Session>
    func setUser(_ user: User, token: AuthToken)
    func clear()
}
