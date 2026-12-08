public import Product

public struct OnTheShelf: Sendable {
    public let product: Product

    public var id: ProductID { product.id }

    public init(product: Product) {
        self.product = product
    }
}
