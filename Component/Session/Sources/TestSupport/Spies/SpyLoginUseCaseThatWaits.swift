public import Session
import TestClock

@MainActor
public final class SpyLoginUseCaseThatWaits: LoginUseCase {
    private let answers = HeldAnswers<Result<Void, LoginError>>()

    public private(set) var calls: [(email: Email, password: Password)] = []

    public init() {}

    public func callAsFunction(email: Email, password: Password) async -> Result<Void, LoginError> {
        calls.append((email, password))
        return await answers.answer()
    }

    public func asked(_ times: Int) async {
        await answers.asked(times)
    }

    public func answer(_ result: Result<Void, LoginError>, toAsk number: Int) {
        answers.give(result, toAsk: number)
    }
}
