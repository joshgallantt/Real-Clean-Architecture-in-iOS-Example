public import Foundation
public import Product

public struct WishlistItem: Equatable, Sendable, Identifiable {
    public let productId: ProductID
    public let dateAdded: Date

    public var id: ProductID { productId }

    public init(productId: ProductID, dateAdded: Date) {
        self.productId = productId
        self.dateAdded = dateAdded
    }
}
