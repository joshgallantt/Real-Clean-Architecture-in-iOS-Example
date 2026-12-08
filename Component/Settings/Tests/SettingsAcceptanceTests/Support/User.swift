import Broadcast
import Foundation
import Session
import SessionTestSupport
import Settings
import SettingsData
import SettingsDI

@MainActor
final class User {
    private let sessions: MainBroadcast<Session>
    private let di: SettingsDI
    private let store: InMemorySettingsStore

    convenience init() {
        self.init(keepingIn: InMemorySettingsStore(on: .thatKeepsWhatItIsGiven), session: .guest)
    }

    convenience init(signedInAs userId: Int) {
        self.init(
            keepingIn: InMemorySettingsStore(on: .thatKeepsWhatItIsGiven),
            session: Self.session(forUserId: userId)
        )
    }

    convenience init(on device: Device) {
        self.init(keepingIn: InMemorySettingsStore(on: device), session: .guest)
    }

    convenience init(on device: Device, signedInAs userId: Int) {
        self.init(keepingIn: InMemorySettingsStore(on: device), session: Self.session(forUserId: userId))
    }

    convenience init(keptByAnOlderBuild json: String, signedInAs userId: Int) throws {
        let store = InMemorySettingsStore(on: .thatKeepsWhatItIsGiven)
        let session = Self.session(forUserId: userId)
        try store.setSettings(try StoredSettings(data: Data(json.utf8)).settings, for: session)
        self.init(keepingIn: store, session: session)
    }

    private init(keepingIn store: InMemorySettingsStore, session: Session) {
        self.sessions = MainBroadcast(session)
        self.store = store
        self.di = SettingsDI(
            getSession: StubGetSessionUseCase(sessions: sessions),
            observeSession: SpyObserveSessionUseCase(sessions: sessions),
            store: store
        )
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

    func leaveAndComeBack() -> User {
        User(keepingIn: store, session: sessions.value)
    }

    private static func session(forUserId userId: Int) -> Session {
        .authenticated(
            .init(
                id: UserID(rawValue: userId),
                email: Email("shopper@example.com"),
                name: PersonName(first: "Ada", last: nil)
            )
        )
    }
}

extension Result where Success == Void, Failure: Equatable {
    var failure: Failure? { if case .failure(let error) = self { error } else { nil } }
}
