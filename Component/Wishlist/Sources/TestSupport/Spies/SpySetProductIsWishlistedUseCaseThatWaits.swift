public import Product
import TestClock
public import Wishlist

@MainActor
public final class SpySetProductIsWishlistedUseCaseThatWaits: SetProductIsWishlistedUseCase {
    private let answers = HeldAnswers<Result<Void, WishlistError>>()

    public private(set) var calls: [(productId: ProductID, isWishlisted: Bool)] = []

    public init() {}

    public func callAsFunction(
        productId: ProductID,
        isWishlisted: Bool
    ) async -> Result<Void, WishlistError> {
        calls.append((productId, isWishlisted))
        return await answers.answer()
    }

    public func asked(_ times: Int) async {
        await answers.asked(times)
    }

    public func answer(_ result: Result<Void, WishlistError>, toAsk number: Int) {
        answers.give(result, toAsk: number)
    }
}
