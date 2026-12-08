public import Product
public import Wishlist

@MainActor
public final class SpySetProductIsWishlistedUseCase: SetProductIsWishlistedUseCase {
    public init() {}

    public var result: Result<Void, WishlistError> = .success(())
    public var onSuccess: (Bool) -> Void = { _ in }
    public private(set) var calls: [(productId: ProductID, isWishlisted: Bool)] = []

    public func callAsFunction(
        productId: ProductID,
        isWishlisted: Bool
    ) async -> Result<Void, WishlistError> {
        calls.append((productId, isWishlisted))
        if case .success = result { onSuccess(isWishlisted) }
        return result
    }
}
