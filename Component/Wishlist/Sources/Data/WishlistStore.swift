public import Session
public import Wishlist

@MainActor
public protocol WishlistStore {
    func getItems(for owner: UserID?) -> [WishlistItem]
    func setItems(_ items: [WishlistItem], for owner: UserID?) throws
}
