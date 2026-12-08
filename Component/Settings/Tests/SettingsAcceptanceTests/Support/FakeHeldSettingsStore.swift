import Session
import Settings
import SettingsData

actor FakeHeldSettingsStore: SettingsStore {
    private let store: SettingsStore
    private var isHolding = false
    private var held: [CheckedContinuation<Void, Never>] = []
    private var waitingForAHeldWrite: [CheckedContinuation<Void, Never>] = []

    init(over store: SettingsStore) {
        self.store = store
    }

    nonisolated func getSettings(for session: Session) -> Settings {
        store.getSettings(for: session)
    }

    func setSettings(_ settings: Settings, for session: Session) async throws {
        if isHolding {
            await withCheckedContinuation { write in
                held.append(write)
                waitingForAHeldWrite.forEach { $0.resume() }
                waitingForAHeldWrite = []
            }
        }
        try await store.setSettings(settings, for: session)
    }

    func holdWrites() {
        isHolding = true
    }

    func untilAWriteIsHeld() async {
        guard held.isEmpty else { return }
        await withCheckedContinuation { waitingForAHeldWrite.append($0) }
    }

    func letWritesThrough() {
        isHolding = false
        held.forEach { $0.resume() }
        held = []
    }
}
