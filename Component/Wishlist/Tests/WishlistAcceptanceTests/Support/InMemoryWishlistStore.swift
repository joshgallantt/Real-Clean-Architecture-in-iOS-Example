import Session
import Wishlist
import WishlistData

@MainActor
final class InMemoryWishlistStore: WishlistStore {
    private var kept: [UserID: [WishlistItem]] = [:]

    func getItems(for owner: UserID?) -> [WishlistItem] {
        guard let owner, let items = kept[owner] else { return [] }
        return items
    }

    func setItems(_ items: [WishlistItem], for owner: UserID?) {
        guard let owner else { return }
        kept[owner] = items
    }
}
