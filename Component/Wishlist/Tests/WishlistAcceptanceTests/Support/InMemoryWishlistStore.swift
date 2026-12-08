import Session
import Wishlist
import WishlistData

@MainActor
final class InMemoryWishlistStore: WishlistStore {
    struct KeepsNothing: Error {}

    private let device: Device
    private var kept: [UserID: [WishlistItem]] = [:]

    init(on device: Device) {
        self.device = device
    }

    func getItems(for owner: UserID?) -> [WishlistItem] {
        guard let owner, let items = kept[owner] else { return [] }
        return items
    }

    func setItems(_ items: [WishlistItem], for owner: UserID?) throws {
        guard let owner else { return }
        guard device == .thatKeepsWhatItIsGiven else { throw KeepsNothing() }
        kept[owner] = items
    }
}
