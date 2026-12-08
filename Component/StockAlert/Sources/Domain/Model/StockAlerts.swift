import Foundation
public import Product

public struct StockAlerts: Equatable, Sendable {
    public let items: [StockAlert]

    public init(items: [StockAlert]) {
        var seen: Set<ProductID> = []
        self.items = items
            .filter { seen.insert($0.productId).inserted }
            .sorted { $0.dateAdded > $1.dateAdded }
    }

    public var isEmpty: Bool { items.isEmpty }

    public var itemCount: Int { items.count }

    public func contains(productId: ProductID) -> Bool {
        items.contains { $0.productId == productId }
    }

    public func adding(_ item: StockAlert) -> StockAlerts {
        guard !contains(productId: item.productId) else { return self }
        return StockAlerts(items: items + [item])
    }

    public func removing(productId: ProductID) -> StockAlerts {
        guard contains(productId: productId) else { return self }
        return StockAlerts(items: items.filter { $0.productId != productId })
    }
}
