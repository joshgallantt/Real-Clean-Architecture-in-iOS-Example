import Foundation
import WishlistData

struct StubLegacyWishlistStore: LegacyWishlistStore {
    let kept: [String: Data]

    func data(forKey key: String) -> Data? {
        kept[key]
    }

    func removeData(forKey key: String) {}
}
