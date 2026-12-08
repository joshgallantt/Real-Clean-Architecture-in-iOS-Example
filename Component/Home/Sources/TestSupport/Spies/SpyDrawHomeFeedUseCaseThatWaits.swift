public import Home
import TestClock

@MainActor
public final class SpyDrawHomeFeedUseCaseThatWaits: DrawHomeFeedUseCase {
    private let answers = HeldAnswers<Result<HomeFeed, HomeError>>()

    public private(set) var callCount = 0

    public init() {}

    public func callAsFunction() async -> Result<HomeFeed, HomeError> {
        callCount += 1
        return await answers.answer()
    }

    public func asked(_ times: Int) async {
        await answers.asked(times)
    }

    public func answer(_ result: Result<HomeFeed, HomeError>, toAsk number: Int) {
        answers.give(result, toAsk: number)
    }
}
