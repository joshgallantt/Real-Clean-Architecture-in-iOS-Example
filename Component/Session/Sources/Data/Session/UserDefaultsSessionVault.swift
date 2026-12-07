public import Foundation

public struct UserDefaultsSessionVault: SessionVault, @unchecked Sendable {
    private let defaults: UserDefaults
    private let key = "session.current"

    public init(defaults: UserDefaults) {
        self.defaults = defaults
    }

    public func read() -> Data? {
        defaults.data(forKey: key)
    }

    public func write(_ data: Data) throws {
        defaults.set(data, forKey: key)
    }

    public func remove() {
        defaults.removeObject(forKey: key)
    }
}
