import Broadcast
import Foundation
public import Product
public import Session
public import StockAlert

@MainActor
public final class DefaultStockAlertRepository: StockAlertRepository {
    private let store: StockAlertStore
    private let currentOwner: @MainActor () -> UserID?
    private let broadcast: MainBroadcast<StockAlerts>
    private var owner: UserID?

    public init(
        store: StockAlertStore,
        owner: @escaping @MainActor () -> UserID?,
        ownerValues: AsyncStream<UserID?>
    ) {
        let present = owner()
        self.store = store
        self.currentOwner = owner
        self.owner = present
        self.broadcast = MainBroadcast(StockAlerts(items: store.getItems(for: present)))

        Task { [weak self] in
            for await _ in ownerValues {
                self?.followOwner()
            }
        }
    }

    public var stockAlerts: StockAlerts {
        followOwner()
        return broadcast.value
    }

    public func stockAlertsValues() -> AsyncStream<StockAlerts> {
        followOwner()
        return broadcast.values()
    }

    public func hasStockAlertValues(productId: ProductID) -> AsyncStream<Bool> {
        followOwner()
        return broadcast.values { $0.contains(productId: productId) }
    }

    public func save(_ stockAlerts: StockAlerts) async throws {
        followOwner()
        let writtenFor = owner
        try await store.setItems(stockAlerts.items, for: writtenFor)
        followOwner()
        guard owner == writtenFor else { return }
        broadcast.send(stockAlerts)
    }

    private func followOwner() {
        let present = currentOwner()
        guard present != owner else { return }
        owner = present
        broadcast.send(StockAlerts(items: store.getItems(for: present)))
    }
}
