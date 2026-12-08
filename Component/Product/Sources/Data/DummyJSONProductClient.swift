import Foundation
public import Networking
public import Product

public struct DummyJSONProductClient: ProductClient {
    private let httpClient: HTTPClient

    public init(httpClient: HTTPClient) {
        self.httpClient = httpClient
    }

    public func fetchProducts(query: CatalogQuery) async throws -> [ProductDTO] {
        let path: String
        var queryItems = [
            URLQueryItem(name: "limit", value: String(query.pageSize)),
            URLQueryItem(name: "skip", value: String(query.page * query.pageSize))
        ]

        switch query.filter {
        case .all:
            path = "products"
        case .search(let term):
            path = "products/search"
            queryItems.append(URLQueryItem(name: "q", value: term.text))
        case .category(let category):
            path = "products/category/\(category.id.rawValue)"
        }

        let response: ProductListResponseDTO = try await httpClient.get(try url(path, queryItems))
        return response.products
    }

    public func fetchProduct(id: ProductID) async throws -> ProductDTO {
        try await httpClient.get(try url("products/\(id.rawValue)", []))
    }

    public func fetchCategories() async throws -> [ProductCategoryDTO] {
        try await httpClient.get(try url("products/categories", []))
    }

    private func url(_ path: String, _ queryItems: [URLQueryItem]) throws -> URL {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "dummyjson.com"
        components.path = "/" + path
        if !queryItems.isEmpty {
            components.queryItems = queryItems
        }
        guard let url = components.url else { throw URLError(.badURL) }
        return url
    }
}
