import Foundation
import Networking
public import Product

public struct FixedProductClient: ProductClient {
    private let shelf = """
    {"total": 14, "skip": 0, "limit": 14, "products": [
    {"id": 1, "title": "Stoneware Mug", "description": "A mug that keeps tea warm.", "category": "kitchen",
     "price": 12.00, "rating": 4.6, "stock": 20, "brand": "Hearth", "thumbnail": "", "images": []},
    {"id": 2, "title": "Cast Iron Pan", "description": "A pan that outlives its owner.", "category": "kitchen",
     "price": 45.00, "rating": 4.8, "stock": 8, "brand": "Hearth", "thumbnail": "", "images": []},
    {"id": 3, "title": "Oak Chopping Board", "description": "A board cut from one piece of oak.",
     "category": "kitchen", "price": 28.00, "rating": 4.4, "stock": 12, "brand": "Hearth", "thumbnail": "",
     "images": []},
    {"id": 4, "title": "Copper Kettle", "description": "A kettle that whistles.", "category": "kitchen",
     "price": 60.00, "rating": 4.9, "stock": 0, "willRestock": true, "brand": "Hearth", "thumbnail": "",
     "images": []},
    {"id": 5, "title": "Linen Tea Towel", "description": "A towel that dries a glass without a mark.",
     "category": "kitchen", "price": 9.50, "rating": 4.1, "stock": 1, "brand": "Hearth", "thumbnail": "",
     "images": []},
    {"id": 6, "title": "Bread Knife", "description": "A knife for a crust.", "category": "kitchen",
     "price": 32.00, "rating": 4.5, "stock": 15, "brand": "Hearth", "thumbnail": "", "images": []},
    {"id": 7, "title": "Brass Watering Can", "description": "A can with a long spout.", "category": "garden",
     "price": 38.00, "rating": 4.7, "stock": 6, "brand": "Plot", "thumbnail": "", "images": []},
    {"id": 8, "title": "Terracotta Pot", "description": "A pot for one plant.", "category": "garden",
     "price": 14.00, "rating": 4.2, "stock": 30, "brand": "Plot", "thumbnail": "", "images": []},
    {"id": 9, "title": "Pruning Shears", "description": "Shears that stay sharp.", "category": "garden",
     "price": 24.00, "rating": 4.3, "stock": 9, "brand": "Plot", "thumbnail": "", "images": []},
    {"id": 10, "title": "Garden Twine", "description": "A ball of jute twine.", "category": "garden",
     "price": 6.00, "rating": 4.0, "stock": 40, "brand": "Plot", "thumbnail": "", "images": []},
    {"id": 11, "title": "Seed Tray", "description": "A tray for twelve seedlings.", "category": "garden",
     "price": 11.00, "rating": 3.9, "stock": 25, "brand": "Plot", "thumbnail": "", "images": []},
    {"id": 12, "title": "Dotted Notebook", "description": "A notebook that lies flat.",
     "category": "stationery", "price": 16.00, "rating": 4.6, "stock": 18, "brand": "Margin", "thumbnail": "",
     "images": []},
    {"id": 13, "title": "Fountain Pen", "description": "A pen with a steel nib.", "category": "stationery",
     "price": 52.00, "rating": 4.8, "stock": 4, "brand": "Margin", "thumbnail": "", "images": []},
    {"id": 14, "title": "Enamel Colander", "description": "A colander the shop no longer sells.",
     "category": "kitchen", "price": 19.00, "rating": 3.5, "stock": 0, "willRestock": false, "brand": "Hearth",
     "thumbnail": "", "images": []}
    ]}
    """

    private let aisles = """
    [{"slug": "kitchen", "name": "Kitchen"}, {"slug": "garden", "name": "Garden"},
     {"slug": "stationery", "name": "Stationery"}]
    """

    public init() {}

    public func fetchProducts(query: CatalogQuery) async throws -> [ProductDTO] {
        let matching = try everything().filter { product in
            switch query.filter {
            case .all: true
            case .search(let term): product.title.localizedCaseInsensitiveContains(term.text)
            case .category(let category): product.category == category.id.rawValue
            }
        }
        return Array(matching.dropFirst(query.page * query.pageSize).prefix(query.pageSize))
    }

    public func fetchProduct(id: ProductID) async throws -> ProductDTO {
        guard let product = try everything().first(where: { $0.id == id.rawValue }) else {
            throw HTTPClientError.server(statusCode: 404)
        }
        return product
    }

    public func fetchCategories() async throws -> [ProductCategoryDTO] {
        try JSONDecoder().decode([ProductCategoryDTO].self, from: Data(aisles.utf8))
    }

    private func everything() throws -> [ProductDTO] {
        try JSONDecoder().decode(ProductListResponseDTO.self, from: Data(shelf.utf8)).products
    }
}
