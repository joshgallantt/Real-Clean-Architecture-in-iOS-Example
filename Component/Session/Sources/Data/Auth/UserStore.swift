public protocol UserStore: Sendable {
    func find(email: String) async -> StoredUser?
    func save(_ user: StoredUser) async
}
