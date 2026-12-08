public import Foundation
import Money
public import Product

extension Product {
    public static func ordinary(id: Int) -> Product {
        fixture(id: id, price: 9.99, category: "beauty", availability: .inStock(remaining: 10))
    }

    public static func stocked(id: Int, price: Decimal) -> Product {
        fixture(id: id, price: price, category: "beauty", availability: .inStock(remaining: 10))
    }

    public static func soldOut(id: Int) -> Product {
        fixture(id: id, price: 9.99, category: "beauty", availability: .outOfStock)
    }

    public static func fixture(
        id: Int,
        price: Decimal,
        category: String,
        availability: Availability
    ) -> Product {
        Product(
            id: pid(id),
            title: "Product \(id)",
            description: "",
            category: CategoryID(rawValue: category),
            price: Money(amount: price, currency: .usd),
            rating: 4.5,
            availability: availability,
            brand: "Acme",
            thumbnail: "https://cdn.example.com/\(id).png",
            images: []
        )
    }
}
