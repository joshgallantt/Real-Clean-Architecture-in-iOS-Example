public import Session
import TestClock

@MainActor
public final class SpyLogoutUseCaseThatWaits: LogoutUseCase {
    private let answers = HeldAnswers<Bool>()

    public private(set) var callCount = 0

    public init() {}

    public func callAsFunction() async {
        callCount += 1
        _ = await answers.answer()
    }

    public func asked(_ times: Int) async {
        await answers.asked(times)
    }

    public func finish(ask number: Int) {
        answers.give(true, toAsk: number)
    }
}
