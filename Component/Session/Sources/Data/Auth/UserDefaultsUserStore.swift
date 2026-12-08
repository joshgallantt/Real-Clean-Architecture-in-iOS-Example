import Foundation
import OSLog

public struct UserDefaultsUserStore: UserStore {
    private let key = "users.database"
    private let log = Logger(subsystem: "Session", category: "Users")

    public init() {}

    public func find(email: String) async -> StoredUser? {
        all().find(email: email)
    }

    public func save(_ user: StoredUser) async {
        do {
            UserDefaults.standard.set(try all().saving(user).data(), forKey: key)
        } catch {
            log.fault("The account could not be kept on this device: \(String(describing: error), privacy: .public)")
        }
    }

    private func all() -> StoredUsers {
        guard let data = UserDefaults.standard.data(forKey: key) else { return StoredUsers() }
        do {
            return try StoredUsers(data: data)
        } catch {
            log.fault("The accounts on this device could not be read: \(String(describing: error), privacy: .public)")
            return StoredUsers()
        }
    }
}
