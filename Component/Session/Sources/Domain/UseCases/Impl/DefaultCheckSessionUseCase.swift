public struct DefaultCheckSessionUseCase: CheckSessionUseCase {
    let sessionRepository: SessionRepository

    public init(sessionRepository: SessionRepository) {
        self.sessionRepository = sessionRepository
    }

    @MainActor
    public func callAsFunction() -> Session {
        sessionRepository.currentSession
    }
}
