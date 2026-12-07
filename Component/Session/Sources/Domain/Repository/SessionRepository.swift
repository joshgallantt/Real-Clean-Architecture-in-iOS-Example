public protocol SessionRepository: Sendable {
    @MainActor
    func sessionValues() -> AsyncStream<Session>

    @MainActor
    var currentSession: Session { get }

    func login(email: Email, password: Password) async -> Result<Void, LoginError>

    func createAccount(
        name: PersonName,
        email: Email,
        password: Password
    ) async -> Result<Void, CreateAccountError>

    func logout() async
}
