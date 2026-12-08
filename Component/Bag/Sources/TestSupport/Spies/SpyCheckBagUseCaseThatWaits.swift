public import Bag
import TestClock

@MainActor
public final class SpyCheckBagUseCaseThatWaits: CheckBagUseCase {
    private let answers = HeldAnswers<CheckedBag>()

    public init() {}

    public func callAsFunction() async -> CheckedBag {
        await answers.answer()
    }

    public func asked(_ times: Int) async {
        await answers.asked(times)
    }

    public func answer(_ said: CheckedBag, toAsk number: Int) {
        answers.give(said, toAsk: number)
    }
}
