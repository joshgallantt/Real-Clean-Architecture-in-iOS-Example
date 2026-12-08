import Broadcast
import Foundation
import Session
import SessionTestSupport
import Settings
import SettingsData
import SettingsDI

@MainActor
final class Shopper {
    private let directory: URL
    private let sessions: MainBroadcast<Session>
    private let di: SettingsDI
    private let store: FakeHeldSettingsStore

    init(in directory: URL = .newTemporaryDirectory, signedInAs userId: Int? = nil) {
        self.directory = directory
        self.sessions = MainBroadcast(Self.session(forUserId: userId))
        let store = FakeHeldSettingsStore(over: FileSettingsStore(directory: directory))
        self.store = store
        self.di = SettingsDI(
            getSession: StubGetSessionUseCase(sessions: sessions),
            observeSession: SpyObserveSessionUseCase(sessions: sessions),
            store: store
        )
    }

    func startsTurningWhileTheDiskIsSlow(_ key: SettingKey, _ isOn: Bool) async -> Task<Void, Never> {
        await store.holdWrites()
        let turning = Task {
            _ = await di.setSettingUseCase(key, isOn: isOn)
        }
        await store.untilAWriteIsHeld()
        return turning
    }

    func theDiskFinishes(_ turning: Task<Void, Never>) async {
        await store.letWritesThrough()
        await turning.value
    }

    var offered: [Setting] {
        get async {
            for await offered in di.observeOfferedSettingsUseCase() {
                return offered
            }
            return []
        }
    }

    func isOn(_ key: SettingKey) async -> Bool? {
        await offered.first { $0.key == key }?.isOn
    }

    func sees(_ key: SettingKey) async -> Bool {
        for await isOn in di.observeSettingUseCase(key) {
            return isOn
        }
        return false
    }

    @discardableResult
    func turn(_ key: SettingKey, _ isOn: Bool) async -> Result<Void, SettingsError> {
        await di.setSettingUseCase(key, isOn: isOn)
    }

    func signIn(asUserId userId: Int) {
        sessions.send(Self.session(forUserId: userId))
    }

    func signOut() {
        sessions.send(.guest)
    }

    func leaveAndComeBack() -> Shopper {
        Shopper(in: directory, signedInAs: signedInUserId)
    }

    private var signedInUserId: Int? {
        if case .authenticated(let user) = sessions.value { return user.id.rawValue }
        return nil
    }

    private static func session(forUserId userId: Int?) -> Session {
        guard let userId else { return .guest }
        return .authenticated(
            User(
                id: UserID(rawValue: userId),
                email: Email("shopper@example.com"),
                name: PersonName(first: "Ada", last: nil)
            )
        )
    }
}

extension URL {
    static var newTemporaryDirectory: URL {
        FileManager.default.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
    }

    static func unwritableDirectory() throws -> URL {
        let file = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try Data("not a directory".utf8).write(to: file)
        return file.appending(path: "settings", directoryHint: .isDirectory)
    }
}

extension Result where Success == Void, Failure: Equatable {
    var failure: Failure? { if case .failure(let error) = self { error } else { nil } }
}
