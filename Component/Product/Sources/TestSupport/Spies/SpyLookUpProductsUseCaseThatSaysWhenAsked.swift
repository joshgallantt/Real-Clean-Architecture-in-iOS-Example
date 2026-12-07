public import Product

@MainActor
public final class SpyLookUpProductsUseCaseThatSaysWhenAsked: LookUpProductsUseCase {
    private struct Waiter {
        let times: Int
        let asked: CheckedContinuation<Void, Never>
    }

    private let shop: LookUpProductsUseCase
    private var waiting: [Waiter] = []

    public private(set) var timesAsked = 0

    public init(over shop: LookUpProductsUseCase) {
        self.shop = shop
    }

    public func callAsFunction(ids: [ProductID]) async -> Result<[Product], ProductError> {
        timesAsked += 1
        let answered = waiting.filter { $0.times <= timesAsked }
        waiting.removeAll { $0.times <= timesAsked }
        answered.forEach { $0.asked.resume() }
        return await shop(ids: ids)
    }

    public func asked(times: Int) async {
        guard timesAsked < times else { return }
        await withCheckedContinuation { asked in
            waiting.append(Waiter(times: times, asked: asked))
        }
    }
}
