public import Product
public import StockAlert
import TestClock

@MainActor
public final class SpyViewStockAlertProductsUseCaseThatWaits: ViewStockAlertProductsUseCase {
    private let answers = HeldAnswers<Result<[Product], ProductError>>()

    public init() {}

    public func callAsFunction() async -> Result<[Product], ProductError> {
        await answers.answer()
    }

    public func asked(_ times: Int) async {
        await answers.asked(times)
    }

    public func answer(_ result: Result<[Product], ProductError>, toAsk number: Int) {
        answers.give(result, toAsk: number)
    }
}
