import Networking
public import Product

public struct UnreachableProductClient: ProductClient {
    public init() {}

    public func fetchProducts(query: CatalogQuery) async throws -> [ProductDTO] {
        throw HTTPClientError.transport
    }

    public func fetchProduct(id: ProductID) async throws -> ProductDTO {
        throw HTTPClientError.transport
    }

    public func fetchCategories() async throws -> [ProductCategoryDTO] {
        throw HTTPClientError.transport
    }
}
