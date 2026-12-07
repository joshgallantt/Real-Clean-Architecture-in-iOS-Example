import Foundation
public import Combine
import OSLog
public import Session

@MainActor
public final class DefaultSessionStore: SessionStore {
    private var authToken: AuthToken?
    private var expiryTask: Task<Void, Never>?
    private let sessionSubject: CurrentValueSubject<Session, Never>
    private let vault: SessionVault
    private let log = Logger(subsystem: "Session", category: "Store")

    public init(vault: SessionVault) {
        self.vault = vault

        if let restored = Self.loadSnapshot(from: vault), !restored.token.isExpired {
            self.authToken = restored.token
            self.sessionSubject = CurrentValueSubject(.authenticated(restored.user))
        } else {
            self.authToken = nil
            self.sessionSubject = CurrentValueSubject(.guest)
            vault.remove()
        }

        if let token = authToken {
            scheduleExpiry(for: token)
        }
    }

    public var session: Session {
        sessionSubject.value
    }

    public var sessionPublisher: AnyPublisher<Session, Never> {
        sessionSubject.eraseToAnyPublisher()
    }

    public func setUser(_ user: User, token: AuthToken) {
        self.authToken = token
        sessionSubject.send(.authenticated(user))
        saveSnapshot(user: user, token: token)
        scheduleExpiry(for: token)
    }

    public func clear() {
        self.authToken = nil
        sessionSubject.send(.guest)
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

    private static func loadSnapshot(from vault: SessionVault) -> (user: User, token: AuthToken)? {
        guard
            let data = vault.read(),
            let snapshot = try? JSONDecoder().decode(SessionSnapshotDTO.self, from: data)
        else {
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
        expiryTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(interval))
            guard !Task.isCancelled else { return }
            self?.clear()
        }
    }

    private func cancelExpiryTask() {
        expiryTask?.cancel()
        expiryTask = nil
    }
}
