import SessionData

actor InMemoryUserStore: UserStore {
    private var users = StoredUsers()

    func find(email: String) -> StoredUser? {
        users.find(email: email)
    }

    func save(_ user: StoredUser) {
        users = users.saving(user)
    }
}
