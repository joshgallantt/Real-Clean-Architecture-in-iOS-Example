public import Bag
import Foundation
import OSLog
public import Session

public struct UserDefaultsBagStore: BagStore {
    private let log = Logger(subsystem: "Bag", category: "Store")

    public init() {}

    public func getBag(for session: Session) -> Bag {
        guard let data = UserDefaults.standard.data(forKey: BagKey(for: session).name) else { return Bag(items: []) }
        do {
            return try StoredBag(data: data).bag
        } catch {
            log.fault("The bag on this device could not be read: \(String(describing: error), privacy: .public)")
            return Bag(items: [])
        }
    }

    public func setBag(_ bag: Bag, for session: Session) {
        do {
            UserDefaults.standard.set(try StoredBag(bag: bag).data(), forKey: BagKey(for: session).name)
        } catch {
            log.fault("The bag could not be kept on this device: \(String(describing: error), privacy: .public)")
        }
    }
}
