public import Foundation
public import StockAlert

public struct StoredStockAlerts: Sendable {
    public let items: [StockAlert]

    public init(items: [StockAlert]) {
        self.items = items
    }

    public init(data: Data) throws {
        items = try JSONDecoder().decode([StockAlertDTO].self, from: data).map { $0.toDomain() }
    }

    public func data() throws -> Data {
        try JSONEncoder().encode(items.map(StockAlertDTO.init(from:)))
    }
}
