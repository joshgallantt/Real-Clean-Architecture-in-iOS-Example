import Broadcast
import Foundation
import OSLog
public import Session

@MainActor
public final class DefaultSessionStore: SessionStore {
    private var authToken: AuthToken?
    private var expiryTask: Task<Void, Never>?
    private let sessions: MainBroadcast<Session>
    private let vault: SessionVault
    private let clock: any Clock<Duration>
    private let log: Logger

    public init(vault: SessionVault, clock: any Clock<Duration>) {
        let log = Logger(subsystem: "Session", category: "Store")
        self.vault = vault
        self.clock = clock
        self.log = log

        if let restored = Self.loadSnapshot(from: vault, log: log), !restored.token.isExpired {
            self.authToken = restored.token
            self.sessions = MainBroadcast(.authenticated(restored.user))
        } else {
            self.authToken = nil
            self.sessions = MainBroadcast(.guest)
            vault.remove()
        }

        if let token = authToken {
            scheduleExpiry(for: token)
        }
    }

    public var session: Session {
        sessions.value
    }

    public func sessionValues() -> AsyncStream<Session> {
        sessions.values()
    }

    public func setUser(_ user: User, token: AuthToken) {
        self.authToken = token
        sessions.send(.authenticated(user))
        saveSnapshot(user: user, token: token)
        scheduleExpiry(for: token)
    }

    public func clear() {
        self.authToken = nil
        sessions.send(.guest)
        vault.remove()
        cancelExpiryTask()
    }

    private func saveSnapshot(user: User, token: AuthToken) {
        let snapshot = SessionSnapshotDTO(
            user: .init(
                id: user.id.rawValue,
                email: user.email.value,
                firstName: user.name.first,
                lastName: user.name.last ?? ""
            ),
            tokenValue: token.value,
            expiresAt: token.expiresAt
        )
        do {
            try vault.write(JSONEncoder().encode(snapshot))
        } catch {
            log.fault("The session could not be kept on this device: \(String(describing: error), privacy: .public)")
        }
    }

    private static func loadSnapshot(from vault: SessionVault, log: Logger) -> (user: User, token: AuthToken)? {
        guard let data = vault.read() else { return nil }
        let snapshot: SessionSnapshotDTO
        do {
            snapshot = try JSONDecoder().decode(SessionSnapshotDTO.self, from: data)
        } catch {
            log.fault("The session on this device could not be read: \(String(describing: error), privacy: .public)")
            return nil
        }
        let user = User(
            id: UserID(rawValue: snapshot.user.id),
            email: Email(snapshot.user.email),
            name: PersonName(first: snapshot.user.firstName, last: snapshot.user.lastName)
        )
        let token = AuthToken(value: snapshot.tokenValue, expiresAt: snapshot.expiresAt)
        return (user, token)
    }

    private func scheduleExpiry(for token: AuthToken) {
        cancelExpiryTask()
        let interval = token.expiresAt.timeIntervalSinceNow
        guard interval > 0 else {
            clear()
            return
        }
        expiryTask = Task { [weak self, clock] in
            do {
                try await clock.sleep(for: .seconds(interval))
            } catch {
                return
            }
            self?.clear()
        }
    }

    private func cancelExpiryTask() {
        expiryTask?.cancel()
        expiryTask = nil
    }
}
