public import Product
import TestClock

@MainActor
public final class SpyBrowseCategoriesUseCaseThatWaits: BrowseCategoriesUseCase {
    private let answers = HeldAnswers<Result<[ProductCategory], ProductError>>()

    public private(set) var callCount = 0

    public init() {}

    public func callAsFunction() async -> Result<[ProductCategory], ProductError> {
        callCount += 1
        return await answers.answer()
    }

    public func asked(_ times: Int) async {
        await answers.asked(times)
    }

    public func answer(_ result: Result<[ProductCategory], ProductError>, toAsk number: Int) {
        answers.give(result, toAsk: number)
    }
}
