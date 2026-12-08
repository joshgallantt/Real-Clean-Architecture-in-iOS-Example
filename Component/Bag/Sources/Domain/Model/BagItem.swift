public import Foundation
public import Money
public import Product

public struct BagItem: Equatable, Sendable, Identifiable {
    public let productId: ProductID
    public let quantity: Int
    public let lastKnownPrice: Money
    public let dateAdded: Date

    public var id: ProductID { productId }

    public var lineTotal: Money { lastKnownPrice * quantity }

    public init(productId: ProductID, quantity: Int, lastKnownPrice: Money, dateAdded: Date) {
        self.productId = productId
        self.quantity = quantity
        self.lastKnownPrice = lastKnownPrice
        self.dateAdded = dateAdded
    }

    public func withQuantity(_ quantity: Int) -> BagItem {
        BagItem(productId: productId, quantity: quantity, lastKnownPrice: lastKnownPrice, dateAdded: dateAdded)
    }

    public func withPrice(_ price: Money) -> BagItem {
        BagItem(productId: productId, quantity: quantity, lastKnownPrice: price, dateAdded: dateAdded)
    }

    func matching(_ product: Product) -> BagItem {
        withPrice(product.price).withQuantity(min(quantity, product.availability.remaining))
    }

    func changes(nowThatTheShopSays product: Product) -> [BagChange] {
        var changes: [BagChange] = []

        if product.price > lastKnownPrice {
            changes.append(.priceWentUp(productId: productId, from: lastKnownPrice, to: product.price))
        } else if product.price < lastKnownPrice {
            changes.append(.priceWentDown(productId: productId, from: lastKnownPrice, to: product.price))
        }

        if quantity > product.availability.remaining {
            changes.append(.onlySomeLeft(productId: productId, available: product.availability.remaining))
        }

        return changes
    }
}
