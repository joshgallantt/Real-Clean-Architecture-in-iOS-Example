import Broadcast
import Foundation
public import Session
public import Settings

@MainActor
public final class DefaultSettingsRepository: SettingsRepository {
    private let store: SettingsStore
    private let broadcast: MainBroadcast<Settings>
    private let currentSession: @MainActor () -> Session
    private var session: Session

    public init(
        store: SettingsStore,
        session: @escaping @MainActor () -> Session,
        sessionValues: AsyncStream<Session>
    ) {
        let present = session()
        self.store = store
        self.currentSession = session
        self.session = present
        self.broadcast = MainBroadcast(store.getSettings(for: present))

        Task { [weak self] in
            for await _ in sessionValues {
                self?.followSession()
            }
        }
    }

    public var settings: Settings {
        followSession()
        return broadcast.value
    }

    public func settingsValues() -> AsyncStream<Settings> {
        followSession()
        return broadcast.values()
    }

    public func settingValues(_ key: SettingKey) -> AsyncStream<Bool> {
        followSession()
        return broadcast.values { $0.value(for: key) }
    }

    public func save(_ settings: Settings) async throws {
        followSession()
        let writtenFor = session
        try await store.setSettings(settings, for: writtenFor)
        followSession()
        guard session.user?.id == writtenFor.user?.id else { return }
        broadcast.send(settings)
    }

    private func followSession() {
        let present = currentSession()
        guard present.user?.id != session.user?.id else { return }
        session = present
        broadcast.send(store.getSettings(for: present))
    }
}
