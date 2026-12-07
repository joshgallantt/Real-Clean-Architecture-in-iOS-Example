public import Product

public protocol WishlistRepository: Sendable {
    @MainActor
    var wishlist: Wishlist { get }

    @MainActor
    func wishlistValues() -> AsyncStream<Wishlist>

    @MainActor
    func isWishlistedValues(productId: ProductID) -> AsyncStream<Bool>

    @MainActor
    func save(_ wishlist: Wishlist) async throws
}
