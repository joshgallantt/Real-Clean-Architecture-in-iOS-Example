public import Product
public import StockAlert
import TestClock

@MainActor
public final class SpySetProductStockAlertUseCaseThatWaits: SetProductStockAlertUseCase {
    private let answers = HeldAnswers<Result<Void, StockAlertError>>()

    public private(set) var calls: [(productId: ProductID, isOn: Bool)] = []

    public init() {}

    public func callAsFunction(
        productId: ProductID,
        isOn: Bool
    ) async -> Result<Void, StockAlertError> {
        calls.append((productId, isOn))
        return await answers.answer()
    }

    public func asked(_ times: Int) async {
        await answers.asked(times)
    }

    public func answer(_ result: Result<Void, StockAlertError>, toAsk number: Int) {
        answers.give(result, toAsk: number)
    }
}
