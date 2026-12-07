public import Product

public protocol ObserveProductIsWishlistedUseCase: Sendable {
    @MainActor
    func callAsFunction(productId: ProductID) -> AsyncStream<Bool>
}

public protocol ObserveWishlistUseCase: Sendable {
    @MainActor
    func callAsFunction() -> AsyncStream<Wishlist>
}

public protocol SetProductIsWishlistedUseCase: Sendable {
    @discardableResult
    func callAsFunction(productId: ProductID, isWishlisted: Bool) async -> Result<Void, WishlistError>
}
