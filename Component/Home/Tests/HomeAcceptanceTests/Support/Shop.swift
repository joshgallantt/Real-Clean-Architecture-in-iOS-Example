import Foundation
import Product

@MainActor
final class Shop: ProductRepository {
    private var categories: [ProductCategory] = []
    private var productsByCategory: [CategoryID: [Product]] = [:]
    private var unreachableCategories: Set<CategoryID> = []

    var cannotBeReached = false
    private(set) var categoryProductRequests: [CategoryID] = []

    func makeUnreachable(_ categoryId: CategoryID) {
        unreachableCategories.insert(categoryId)
    }

    func sell(_ category: ProductCategory, _ products: [Product]) {
        if !categories.contains(category) { categories.append(category) }
        productsByCategory[category.id] = products
    }

    func getCategories() async -> Result<[ProductCategory], ProductError> {
        if cannotBeReached { return .failure(.unavailable) }
        return .success(categories)
    }

    func getProducts(matching query: CatalogQuery) async -> Result<[Product], ProductError> {
        guard case .category(let category) = query.filter else { return .success([]) }
        categoryProductRequests.append(category.id)
        if cannotBeReached { return .failure(.unavailable) }
        if unreachableCategories.contains(category.id) { return .failure(.unavailable) }
        let all = productsByCategory[category.id] ?? []
        return .success(Array(all.prefix(query.pageSize)))
    }

    func getProducts(ids: [ProductID]) async -> Result<[Product], ProductError> {
        .success([])
    }

    func getProduct(id: ProductID) async -> Result<Product, ProductError> {
        .failure(.notFound)
    }
}
