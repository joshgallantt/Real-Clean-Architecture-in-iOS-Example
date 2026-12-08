public import Product
import TestClock

@MainActor
public final class SpyBrowseCatalogUseCaseThatWaits: BrowseCatalogUseCase {
    private let answers = HeldAnswers<Result<[Product], ProductError>>()

    public private(set) var queries: [CatalogQuery] = []

    public init() {}

    public func callAsFunction(matching query: CatalogQuery) async -> Result<[Product], ProductError> {
        queries.append(query)
        return await answers.answer()
    }

    public func asked(_ times: Int) async {
        await answers.asked(times)
    }

    public func answer(_ result: Result<[Product], ProductError>, toAsk number: Int) {
        answers.give(result, toAsk: number)
    }
}
