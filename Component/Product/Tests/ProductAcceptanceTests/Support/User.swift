import Product
import ProductData
import ProductDI

struct User {
    typealias Trouble = FakeCatalog.Trouble

    private let catalog: FakeCatalog
    private let di: ProductDI

    init() {
        self.init(catalog: FakeCatalog())
    }

    init(shopSells items: [CatalogItem]) {
        self.init(catalog: FakeCatalog(items: items))
    }

    private init(catalog: FakeCatalog) {
        self.catalog = catalog
        self.di = ProductDI(client: DummyJSONProductClient(httpClient: catalog))
    }

    func losesSignal() async {
        await catalog.goOffline()
    }

    func runsInto(_ trouble: Trouble) async {
        await catalog.runInto(trouble)
    }

    func browse(page: Int = 0, pageSize: Int = 30) async -> Result<[Product], ProductError> {
        await di.browseCatalogUseCase(matching: .all(page: page, pageSize: pageSize))
    }

    func search(_ text: String, page: Int = 0, pageSize: Int = 30) async -> Result<[Product], ProductError> {
        guard let term = SearchTerm(text) else { return .success([]) }
        return await di.browseCatalogUseCase(matching: .search(term, page: page, pageSize: pageSize))
    }

    func browse(_ category: ProductCategory, page: Int = 0, pageSize: Int = 30) async -> Result<[Product], ProductError> {
        await di.browseCatalogUseCase(matching: .category(category, page: page, pageSize: pageSize))
    }

    func categories() async -> Result<[ProductCategory], ProductError> {
        await di.browseCategoriesUseCase()
    }

    func open(productId: Int) async -> Result<Product, ProductError> {
        await di.viewProductUseCase(id: ProductID(rawValue: productId))
    }

    func products(withIds ids: [Int]) async -> Result<[Product], ProductError> {
        await di.lookUpProductsUseCase(ids: ids.map { ProductID(rawValue: $0) })
    }
}

extension Result {
    var success: Success? { try? get() }
}
