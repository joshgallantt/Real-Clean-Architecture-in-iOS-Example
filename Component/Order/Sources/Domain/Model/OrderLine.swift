public import Money
public import Product

public struct OrderLine: Equatable, Sendable, Identifiable {
    public let productId: ProductID
    public let quantity: Int

    public let pricePaid: Money

    public var id: ProductID { productId }

    public var lineTotal: Money { pricePaid * quantity }

    public init(productId: ProductID, quantity: Int, pricePaid: Money) {
        self.productId = productId
        self.quantity = quantity
        self.pricePaid = pricePaid
    }
}
