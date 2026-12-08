import Foundation
import Product
import ProductTestSupport

func products(_ ids: ClosedRange<Int>, category: String) -> [Product] {
    ids.map { Product.fixture(id: $0, price: 9.99, category: category, availability: .inStock(remaining: 10)) }
}

extension ProductCategory {
    static let beauty = ProductCategory(id: CategoryID(rawValue: "beauty"), name: "Beauty")
    static let fragrances = ProductCategory(id: CategoryID(rawValue: "fragrances"), name: "Fragrances")
    static let furniture = ProductCategory(id: CategoryID(rawValue: "furniture"), name: "Furniture")
    static let kitchen = ProductCategory(id: CategoryID(rawValue: "kitchen"), name: "Kitchen")
    static let sports = ProductCategory(id: CategoryID(rawValue: "sports"), name: "Sports")
    static let toys = ProductCategory(id: CategoryID(rawValue: "toys"), name: "Toys")
    static let books = ProductCategory(id: CategoryID(rawValue: "books"), name: "Books")
}
