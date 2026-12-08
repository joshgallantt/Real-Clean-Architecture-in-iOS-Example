public import Foundation
public import Order

public struct StoredOrders: Sendable {
    public let orders: Orders

    public init(orders: Orders) {
        self.orders = orders
    }

    public init(data: Data) throws {
        orders = Orders(try JSONDecoder().decode([OrderDTO].self, from: data).compactMap { $0.toDomain() })
    }

    public func data() throws -> Data {
        try JSONEncoder().encode(orders.all.map(OrderDTO.init(from:)))
    }
}
