import Foundation
public import Session
public import SessionData

public struct SessionDI {
    private let sessionStore: SessionStore
    private let authClient: AuthClient

    private let sessionRepository: SessionRepository

    public let loginUseCase: LoginUseCase
    public let createAccountUseCase: CreateAccountUseCase
    public let logoutUseCase: LogoutUseCase
    public let checkSessionUseCase: CheckSessionUseCase
    public let observeSessionUseCase: ObserveSessionUseCase

    @MainActor
    public init(
        sessionStore: SessionStore,
        authClient: AuthClient
    ) {
        self.sessionStore = sessionStore
        self.authClient = authClient

        let repository = DefaultSessionRepository(sessionStore: sessionStore, authClient: authClient)
        self.sessionRepository = repository

        self.loginUseCase = DefaultLoginUseCase(sessionRepository: repository)
        self.createAccountUseCase = DefaultCreateAccountUseCase(sessionRepository: repository)
        self.logoutUseCase = DefaultLogoutUseCase(sessionRepository: repository)
        self.checkSessionUseCase = DefaultCheckSessionUseCase(sessionRepository: repository)
        self.observeSessionUseCase = DefaultObserveSessionUseCase(sessionRepository: repository)
    }
}
