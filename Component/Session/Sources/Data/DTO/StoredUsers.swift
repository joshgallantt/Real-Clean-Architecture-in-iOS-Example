public import Foundation

public struct StoredUsers: Sendable {
    private let byEmail: [String: StoredUser]

    public init() {
        byEmail = [:]
    }

    public init(data: Data) throws {
        byEmail = try JSONDecoder().decode([String: StoredUser].self, from: data)
    }

    private init(byEmail: [String: StoredUser]) {
        self.byEmail = byEmail
    }

    public func data() throws -> Data {
        try JSONEncoder().encode(byEmail)
    }

    public func find(email: String) -> StoredUser? {
        byEmail[email.lowercased()]
    }

    public func saving(_ user: StoredUser) -> StoredUsers {
        var byEmail = byEmail
        byEmail[user.email.lowercased()] = user
        return StoredUsers(byEmail: byEmail)
    }
}
