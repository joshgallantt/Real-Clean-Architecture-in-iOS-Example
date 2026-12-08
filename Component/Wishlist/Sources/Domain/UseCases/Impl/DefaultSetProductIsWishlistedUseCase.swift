import Foundation
public import Product
public import Session

public struct DefaultSetProductIsWishlistedUseCase: SetProductIsWishlistedUseCase {
    private let repository: WishlistRepository
    private let checkSession: CheckSessionUseCase

    public init(repository: WishlistRepository, checkSession: CheckSessionUseCase) {
        self.repository = repository
        self.checkSession = checkSession
    }

    @MainActor
    @discardableResult
    public func callAsFunction(
        productId: ProductID,
        isWishlisted: Bool
    ) async -> Result<Void, WishlistError> {
        guard checkSession().isLoggedIn else {
            return .failure(.unauthenticated)
        }

        let wishlist = repository.wishlist
        let updated = isWishlisted
            ? wishlist.adding(WishlistItem(productId: productId, dateAdded: Date()))
            : wishlist.removing(productId: productId)

        repository.save(updated)
        return .success(())
    }
}
