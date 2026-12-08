import Money
public import Product

@MainActor
public final class FakeLookUpProductsUseCase: LookUpProductsUseCase {
    public var stock: [OnTheShelf] = []
    public var cannotBeReached = false
    public var soldOut: Set<ProductID> = []
    public private(set) var asked: [[ProductID]] = []

    public init() {}

    public var stillSells: Set<ProductID> {
        get { Set(stock.map(\.id)) }
        set { stock = newValue.sorted { $0.rawValue < $1.rawValue }.map { OnTheShelf(product: .ordinary(id: $0.rawValue)) } }
    }

    public func sells(_ ids: Int...) {
        stillSells = Set(ids.map(pid))
    }

    public func callAsFunction(ids: [ProductID]) async -> Result<[Product], ProductError> {
        asked.append(ids)
        guard !cannotBeReached else { return .failure(.unavailable) }
        let wanted = Set(ids)
        return .success(
            stock
                .filter { wanted.contains($0.id) }
                .map { shelf in
                    soldOut.contains(shelf.id) ? shelf.product.soldOut : shelf.product
                }
        )
    }
}

private extension Product {
    var soldOut: Product {
        Product(
            id: id,
            title: title,
            description: description,
            category: category,
            price: price,
            rating: rating,
            availability: .outOfStock,
            brand: brand,
            thumbnail: thumbnail,
            images: images
        )
    }
}
