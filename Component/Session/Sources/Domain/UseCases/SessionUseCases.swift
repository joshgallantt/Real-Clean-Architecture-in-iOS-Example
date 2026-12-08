public protocol CreateAccountUseCase: Sendable {
    func callAsFunction(
        name: PersonName,
        email: Email,
        password: Password
    ) async -> Result<Void, CreateAccountError>
}

public protocol CheckSessionUseCase: Sendable {
    @MainActor
    func callAsFunction() -> Session
}

public protocol LoginUseCase: Sendable {
    func callAsFunction(email: Email, password: Password) async -> Result<Void, LoginError>
}

public protocol LogoutUseCase: Sendable {
    func callAsFunction() async
}

public protocol ObserveSessionUseCase: Sendable {
    @MainActor
    func callAsFunction() -> AsyncStream<Session>
}
