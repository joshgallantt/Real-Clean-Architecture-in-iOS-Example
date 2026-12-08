import Testing
import Money
import Product
import Foundation

@Suite("Shopping the catalog")
struct ShoppingTheCatalogTests {
    @Test("The user opens the app and sees the first page of products")
    func opensTheApp() async {
        let user = User()

        let firstPage = await user.browse(page: 0, pageSize: 3)

        #expect(firstPage.success?.map(\.title) == [
            "Mascara Lash Princess",
            "Eyeshadow Palette",
            "Powder Canister"
        ])
    }

    @Test("The user who scrolls to the end gets the next page, and nothing already seen")
    func scrollsToTheNextPage() async {
        let user = User()

        let firstPage = await user.browse(page: 0, pageSize: 3)
        let secondPage = await user.browse(page: 1, pageSize: 3)

        #expect(secondPage.success?.map(\.title) == [
            "Red Lipstick",
            "Calvin Klein CK One",
            "Dolce Shine Eau de"
        ])
        let seen = Set(firstPage.success?.map(\.id) ?? [])
        #expect(seen.isDisjoint(with: Set(secondPage.success?.map(\.id) ?? [])))
    }

    @Test("The user picks a category from the list and sees only that category's products")
    func narrowsToACategory() async throws {
        let user = User()

        let categories = await user.categories()
        #expect(categories.success?.map(\.name) == ["Beauty", "Fragrances", "Furniture"])

        let fragrances = try #require(categories.success?.first { $0.name == "Fragrances" })
        let products = await user.browse(fragrances)

        #expect(products.success?.map(\.title) == ["Calvin Klein CK One", "Dolce Shine Eau de"])
    }

    @Test("The user searches for something the shop stocks and sees the matches")
    func searches() async {
        let user = User()

        let results = await user.search("Annibale")

        #expect(results.success?.map(\.title) == ["Annibale Colombo Bed", "Annibale Colombo Sofa"])
    }

    @Test("The user who types spaces either side of a search has not searched for the spaces")
    func searchIgnoresSurroundingSpace() async {
        let user = User()

        let padded = await user.search("  Annibale  ")

        #expect(padded.success?.map(\.title) == ["Annibale Colombo Bed", "Annibale Colombo Sofa"])
    }

    @Test("The user who taps search with nothing typed searches for nothing")
    func searchesForNothing() async {
        let user = User()

        #expect(await user.search("   ").success == [])
    }

    @Test("The user can open a product the shop lists without a brand")
    func productWithoutABrand() async throws {
        let user = User(shopSells: [
            CatalogItem(id: 1, title: "Annibale Colombo Bed", category: "furniture", brand: nil)
        ])

        let product = try #require(await user.open(productId: 1).success)

        #expect(product.title == "Annibale Colombo Bed")
    }

    @Test("The user opens a product from the grid and sees its details")
    func opensAProduct() async {
        let user = User()

        let product = await user.open(productId: 5)

        #expect(product.success?.title == "Calvin Klein CK One")
        #expect(product.success?.price == Money(amount: 49.99, currency: .usd))
    }

    @Test("The user returns to a screen that remembered ids and gets the products back, in order")
    func returnsToASavedSet() async {
        let user = User()

        let products = await user.products(withIds: [6, 1, 8])

        #expect(products.success?.map(\.title) == [
            "Dolce Shine Eau de",
            "Mascara Lash Princess",
            "Annibale Colombo Sofa"
        ])
    }

    @Test("The user sees what the shop can and cannot supply, and which absences are temporary")
    func seesWhatIsAvailable() async throws {
        let user = User(shopSells: [
            CatalogItem(id: 1, title: "In Stock", category: "beauty", stock: 4),
            CatalogItem(id: 2, title: "Back Soon", category: "beauty", stock: 0)
        ])

        let products = try #require(await user.browse(page: 0, pageSize: 30).success)

        #expect(products.map(\.availability) == [.inStock(remaining: 4), .outOfStock])
    }

    @Test("The user who cannot reach the shop is told, rather than shown an empty catalog")
    func cannotReachTheShop() async {
        let user = User()
        await user.losesSignal()

        #expect(await user.browse(page: 0, pageSize: 30) == .failure(.unavailable))
    }

    @Test("The user who goes offline mid-session sees the failure on their next action, not stale results")
    func goesOfflineMidSession() async {
        let user = User()

        let beforeLosingSignal = await user.browse(page: 0, pageSize: 3)
        await user.losesSignal()
        let afterLosingSignal = await user.browse(page: 1, pageSize: 3)

        #expect(beforeLosingSignal.success?.count == 3)
        #expect(afterLosingSignal == .failure(.unavailable))
    }

    @Test(
        "The user reads every way the shop can fail to answer the same: it is not available",
        arguments: [User.Trouble.noSignal, .shopIsBroken, .answersNonsense]
    )
    func troubleReadsAsUnavailable(_ trouble: User.Trouble) async {
        let user = User()
        await user.runsInto(trouble)

        #expect(await user.browse(page: 0, pageSize: 30) == .failure(.unavailable))
        #expect(await user.categories() == .failure(.unavailable))
    }

    @Test("The user is told a product the shop no longer lists is gone, which is not the same as unreachable")
    func productIsGone() async {
        let user = User()

        #expect(await user.open(productId: 999) == .failure(.notFound))

        await user.losesSignal()
        #expect(await user.open(productId: 1) == .failure(.unavailable))
    }
}
