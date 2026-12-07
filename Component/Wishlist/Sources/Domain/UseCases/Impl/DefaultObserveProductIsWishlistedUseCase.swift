public import Product

public struct DefaultObserveProductIsWishlistedUseCase: ObserveProductIsWishlistedUseCase {
    private let repository: WishlistRepository

    public init(repository: WishlistRepository) {
        self.repository = repository
    }

    @MainActor
    public func callAsFunction(productId: ProductID) -> AsyncStream<Bool> {
        repository.isWishlistedValues(productId: productId)
    }
}
