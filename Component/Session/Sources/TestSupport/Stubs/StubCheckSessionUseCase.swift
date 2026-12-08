public import Broadcast
public import Session

@MainActor
public final class StubCheckSessionUseCase: CheckSessionUseCase {
    public let sessions: MainBroadcast<Session>

    public init(_ session: Session = .guest) {
        self.sessions = MainBroadcast(session)
    }

    public init(sessions: MainBroadcast<Session>) {
        self.sessions = sessions
    }

    public var session: Session {
        get { sessions.value }
        set { sessions.send(newValue) }
    }

    @MainActor
    public func callAsFunction() -> Session { sessions.value }
}
