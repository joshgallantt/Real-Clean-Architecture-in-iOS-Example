import Foundation
public import Money
public import Product

public struct Bag: Equatable, Sendable {
    public let items: [BagItem]

    public init(items: [BagItem]) {
        var order: [ProductID] = []
        var byProduct: [ProductID: BagItem] = [:]

        for item in items where item.quantity > 0 {
            if let existing = byProduct[item.productId] {
                byProduct[item.productId] = existing.withQuantity(existing.quantity + item.quantity)
            } else {
                byProduct[item.productId] = item
                order.append(item.productId)
            }
        }

        self.items = order
            .compactMap { byProduct[$0] }
            .sorted { $0.dateAdded > $1.dateAdded }
    }

    public var total: Money? {
        Money.total(of: items.map(\.lineTotal))
    }

    public var itemCount: Int {
        items.reduce(0) { $0 + $1.quantity }
    }

    public var isEmpty: Bool {
        items.isEmpty
    }

    public func holds(productId: ProductID) -> Bool {
        items.contains { $0.productId == productId }
    }

    public func quantity(of productId: ProductID) -> Int {
        items.first { $0.productId == productId }?.quantity ?? 0
    }

    public func setting(_ item: BagItem) -> Bag {
        guard item.quantity > 0 else { return removing(productId: item.productId) }
        guard let existing = items.first(where: { $0.productId == item.productId }) else {
            return Bag(items: items + [item])
        }
        return replacing(existing.withQuantity(item.quantity).withPrice(item.lastKnownPrice))
    }

    public func removing(productId: ProductID) -> Bag {
        Bag(items: items.filter { $0.productId != productId })
    }

    private func replacing(_ item: BagItem) -> Bag {
        Bag(items: items.map { $0.productId == item.productId ? item : $0 })
    }

    public func lines(toBecome other: Bag) -> [BagItem] {
        let leaving = items
            .filter { !other.holds(productId: $0.productId) }
            .map { $0.withQuantity(0) }

        return leaving + other.items.filter { !items.contains($0) }
    }

    public func checked(against products: [Product], asked: Set<ProductID>) -> CheckedBag {
        let shop = Dictionary(products.map { ($0.id, $0) }, uniquingKeysWith: { _, latest in latest })
        var kept: [BagItem] = []
        var changes: [BagChange] = []

        for line in items {
            guard let says = shop[line.productId] else {
                if !asked.contains(line.productId) { kept.append(line) }
                continue
            }

            guard says.availability.isAvailable else {
                changes.append(.soldOut(productId: line.productId))
                continue
            }

            changes.append(contentsOf: line.changes(nowThatTheShopSays: says))
            kept.append(line.matching(says))
        }

        return CheckedBag(bag: Bag(items: kept), changes: changes, products: products, asked: asked)
    }
}
