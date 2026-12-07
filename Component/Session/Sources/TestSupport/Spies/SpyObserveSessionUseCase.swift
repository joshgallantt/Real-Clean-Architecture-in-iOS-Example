public import Broadcast
public import Session

@MainActor
public final class SpyObserveSessionUseCase: ObserveSessionUseCase {
    public let sessions: MainBroadcast<Session>
    public private(set) var callCount = 0

    public init(_ session: Session = .guest) {
        self.sessions = MainBroadcast(session)
    }

    public init(sessions: MainBroadcast<Session>) {
        self.sessions = sessions
    }

    public init(initial: Session) {
        self.sessions = MainBroadcast(initial)
    }

    public func send(_ session: Session) {
        sessions.send(session)
    }

    public func callAsFunction() -> AsyncStream<Session> {
        callCount += 1
        return sessions.values()
    }
}
