import Foundation
import OSLog
public import Session
public import Wishlist

public struct UserDefaultsWishlistStore: WishlistStore {
    private let log = Logger(subsystem: "Wishlist", category: "Store")

    public init() {}

    public func getItems(for owner: UserID?) -> [WishlistItem] {
        guard let owner, let data = UserDefaults.standard.data(forKey: WishlistKey(for: owner).name) else { return [] }
        do {
            return try StoredWishlist(data: data).items
        } catch {
            log.fault("The wishlist on this device could not be read: \(String(describing: error), privacy: .public)")
            return []
        }
    }

    public func setItems(_ items: [WishlistItem], for owner: UserID?) {
        guard let owner else { return }
        do {
            UserDefaults.standard.set(try StoredWishlist(items: items).data(), forKey: WishlistKey(for: owner).name)
        } catch {
            log.fault("The wishlist could not be kept on this device: \(String(describing: error), privacy: .public)")
        }
    }
}
