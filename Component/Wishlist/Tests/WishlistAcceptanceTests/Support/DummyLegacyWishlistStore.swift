import Foundation
import WishlistData

struct DummyLegacyWishlistStore: LegacyWishlistStore {
    func data(forKey key: String) -> Data? {
        nil
    }

    func removeData(forKey key: String) {}
}
