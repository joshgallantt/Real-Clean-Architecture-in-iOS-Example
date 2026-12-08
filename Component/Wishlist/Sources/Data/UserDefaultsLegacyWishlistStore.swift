public import Foundation

public struct UserDefaultsLegacyWishlistStore: LegacyWishlistStore {
    public init() {}

    public func data(forKey key: String) -> Data? {
        UserDefaults.standard.data(forKey: key)
    }

    public func removeData(forKey key: String) {
        UserDefaults.standard.removeObject(forKey: key)
    }
}
