import Session
import StockAlert
import StockAlertData

@MainActor
final class InMemoryStockAlertStore: StockAlertStore {
    struct KeepsNothing: Error {}

    private let device: Device
    private var kept: [UserID: [StockAlert]] = [:]

    init(on device: Device) {
        self.device = device
    }

    func getItems(for owner: UserID?) -> [StockAlert] {
        guard let owner, let items = kept[owner] else { return [] }
        return items
    }

    func setItems(_ items: [StockAlert], for owner: UserID?) throws {
        guard let owner else { return }
        guard device == .thatKeepsWhatItIsGiven else { throw KeepsNothing() }
        kept[owner] = items
    }
}
