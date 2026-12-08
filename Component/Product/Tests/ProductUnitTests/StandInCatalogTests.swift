import Testing
import Product
import ProductData
import ProductDI

@Suite("The catalogs a walk of the app starts with")
struct StandInCatalogTests {
    private let fixed = ProductDI(client: FixedProductClient())
    private let unreachable = ProductDI(client: UnreachableProductClient())

    @Test("The fixed catalog sells thirteen products and leaves out the one it stopped selling")
    func fixedCatalogSellsThirteenProducts() async {
        let products = await fixed.browseCatalogUseCase(matching: .all(page: 0, pageSize: 30))

        #expect(products.map { $0.map(\.title).contains("Stoneware Mug") } == .success(true))
        #expect(products.map { $0.map(\.title).contains("Enamel Colander") } == .success(false))
        #expect(products.map(\.count) == .success(13))
    }

    @Test("The fixed catalog has two categories that fill a carousel and one that does not")
    func fixedCatalogHasThreeCategories() async {
        let categories = await fixed.browseCategoriesUseCase()
        let kitchen = ProductCategory(id: CategoryID(rawValue: "kitchen"), name: "Kitchen")
        let stationery = ProductCategory(id: CategoryID(rawValue: "stationery"), name: "Stationery")

        let inKitchen = await fixed.browseCatalogUseCase(matching: .category(kitchen, page: 0, pageSize: 30))
        let inStationery = await fixed.browseCatalogUseCase(matching: .category(stationery, page: 0, pageSize: 30))

        #expect(categories.map { $0.map(\.name) } == .success(["Kitchen", "Garden", "Stationery"]))
        #expect(inKitchen.map(\.count) == .success(6))
        #expect(inStationery.map(\.count) == .success(2))
    }

    @Test("The fixed catalog has one product sold out and one with a single one left")
    func fixedCatalogHasASoldOutProduct() async {
        let kettle = await fixed.viewProductUseCase(id: ProductID(rawValue: 4))
        let towel = await fixed.viewProductUseCase(id: ProductID(rawValue: 5))

        #expect(kettle.map(\.availability) == .success(.outOfStock))
        #expect(towel.map(\.availability) == .success(.inStock(remaining: 1)))
    }

    @Test("The fixed catalog finds a product by a word in its name, a page at a time")
    func fixedCatalogSearches() async throws {
        let term = try #require(SearchTerm("garden"))

        let first = await fixed.browseCatalogUseCase(matching: .search(term, page: 0, pageSize: 1))
        let second = await fixed.browseCatalogUseCase(matching: .search(term, page: 1, pageSize: 1))

        #expect(first.map { $0.map(\.title) } == .success(["Garden Twine"]))
        #expect(second.map { $0.map(\.title) } == .success([]))
    }

    @Test("The fixed catalog has never heard of a product it does not sell")
    func fixedCatalogDoesNotKnowAStranger() async {
        let stranger = await fixed.viewProductUseCase(id: ProductID(rawValue: 99))
        let dropped = await fixed.viewProductUseCase(id: ProductID(rawValue: 14))

        #expect(stranger.map(\.title) == .failure(.notFound))
        #expect(dropped.map(\.title) == .failure(.notFound))
    }

    @Test("The unreachable catalog answers nothing it is asked")
    func unreachableCatalogAnswersNothing() async {
        let categories = await unreachable.browseCategoriesUseCase()
        let products = await unreachable.browseCatalogUseCase(matching: .all(page: 0, pageSize: 30))
        let product = await unreachable.viewProductUseCase(id: ProductID(rawValue: 1))

        #expect(categories.map(\.count) == .failure(.unavailable))
        #expect(products.map(\.count) == .failure(.unavailable))
        #expect(product.map(\.title) == .failure(.unavailable))
    }
}
