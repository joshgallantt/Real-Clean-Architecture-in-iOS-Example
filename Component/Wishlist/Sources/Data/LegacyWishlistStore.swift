public import Foundation

public protocol LegacyWishlistStore: Sendable {
    func data(forKey key: String) -> Data?
    func removeData(forKey key: String)
}
