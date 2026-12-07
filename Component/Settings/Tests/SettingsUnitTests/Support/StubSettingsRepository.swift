import Broadcast
import Foundation
@testable import Settings

@MainActor
final class StubSettingsRepository: SettingsRepository {
    private let broadcast: MainBroadcast<Settings>

    var whenItCannotKeep = false
    private(set) var saves: [Settings] = []

    init(_ settings: Settings = Settings()) {
        broadcast = MainBroadcast(settings)
    }

    var settings: Settings { broadcast.value }

    func settingsValues() -> AsyncStream<Settings> { broadcast.values() }

    func settingValues(_ key: SettingKey) -> AsyncStream<Bool> {
        broadcast.values { $0.value(for: key) }
    }

    func save(_ settings: Settings) async throws {
        if whenItCannotKeep { throw CouldNotKeep() }
        saves.append(settings)
        broadcast.send(settings)
    }

    func send(_ settings: Settings) { broadcast.send(settings) }

    struct CouldNotKeep: Error {}
}
