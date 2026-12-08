public import Product
public import StockAlert
import TestClock

@MainActor
public final class SpyGetStockAlertProductsUseCaseThatWaits: GetStockAlertProductsUseCase {
    private let answers = HeldAnswers<Result<[Product], StockAlertError>>()

    public init() {}

    public func callAsFunction() async -> Result<[Product], StockAlertError> {
        await answers.answer()
    }

    public func asked(_ times: Int) async {
        await answers.asked(times)
    }

    public func answer(_ result: Result<[Product], StockAlertError>, toAsk number: Int) {
        answers.give(result, toAsk: number)
    }
}
