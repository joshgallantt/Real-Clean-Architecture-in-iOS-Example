import Foundation
import Money
import Product

nonisolated struct DemoShop: Sendable {
    enum Mood {
        case ordinary
        case soldOut
        case gone
        case nearlyGone
        case dearer
        case cheaper
    }

    let offset: Int

    init(offset: Int) {
        self.offset = offset
    }

    func mood(of id: ProductID) -> Mood {
        switch (id.rawValue + offset) % 10 {
        case 0: .gone
        case 1: .dearer
        case 2: .cheaper
        case 3: .soldOut
        case 4: .nearlyGone
        case 5: .soldOut
        default: .ordinary
        }
    }

    func isStillSold(_ id: ProductID) -> Bool {
        mood(of: id) != .gone
    }

    func asItIsToday(_ product: Product) -> Product {
        switch mood(of: product.id) {
        case .ordinary, .gone:
            product

        case .soldOut:
            copy(product, price: product.price, availability: .outOfStock)

        case .nearlyGone:
            copy(product, price: product.price, availability: .inStock(remaining: 1))

        case .dearer:
            copy(product, price: scaled(product.price, by: 1.2), availability: product.availability)

        case .cheaper:
            copy(product, price: scaled(product.price, by: 0.8), availability: product.availability)
        }
    }
}

struct DemoProductRepository: ProductRepository {
    let wrapped: ProductRepository
    let shop: DemoShop

    func getProducts(matching query: CatalogQuery) async -> Result<[Product], ProductError> {
        await wrapped.getProducts(matching: query)
            .map { $0.filter { shop.isStillSold($0.id) }.map(shop.asItIsToday) }
    }

    func getProducts(ids: [ProductID]) async -> Result<[Product], ProductError> {
        await wrapped.getProducts(ids: ids)
            .map { $0.filter { shop.isStillSold($0.id) }.map(shop.asItIsToday) }
    }

    func getProduct(id: ProductID) async -> Result<Product, ProductError> {
        guard shop.isStillSold(id) else { return .failure(.notFound) }
        return await wrapped.getProduct(id: id).map(shop.asItIsToday)
    }

    func getCategories() async -> Result<[ProductCategory], ProductError> {
        await wrapped.getCategories()
    }
}

private nonisolated func copy(
    _ product: Product,
    price: Money,
    availability: Availability
) -> Product {
    Product(
        id: product.id,
        title: product.title,
        description: product.description,
        category: product.category,
        price: price,
        rating: product.rating,
        availability: availability,
        brand: product.brand,
        thumbnail: product.thumbnail,
        images: product.images
    )
}

private nonisolated func scaled(_ amount: Money, by factor: Double) -> Money {
    Money(minorUnits: Int((Double(amount.minorUnits) * factor).rounded()), currency: amount.currency)
}
