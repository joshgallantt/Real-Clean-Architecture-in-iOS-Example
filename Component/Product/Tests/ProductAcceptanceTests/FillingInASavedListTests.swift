import Testing
import Product

@Suite("Coming back to a list of things the shopper saved")
struct FillingInASavedListTests {
    @Test("The user who saved nothing needs nothing from the shop")
    func nothingSaved() async {
        let user = User()

        #expect(await user.products(withIds: []).success == [])
    }

    @Test("The user gets a saved list back in the order they saved it, not the order the shop answered")
    func keepsTheShoppersOrder() async {
        let user = User()

        let products = await user.products(withIds: [6, 1, 8])

        #expect(products.success?.map(\.title) == [
            "Dolce Shine Eau de",
            "Mascara Lash Princess",
            "Annibale Colombo Sofa"
        ])
    }

    @Test("The user who saved something since delisted gets the rest of the list without it")
    func delistedDropsOut() async {
        let user = User()

        let products = await user.products(withIds: [1, 999, 8])

        #expect(products.success?.map(\.title) == ["Mascara Lash Princess", "Annibale Colombo Sofa"])
    }

    @Test("The user whose saved list is nothing but delisted things gets an empty list, not a broken one")
    func everythingDelisted() async {
        let user = User()

        #expect(await user.products(withIds: [998, 999]).success == [])
    }

    @Test("The user who cannot be told about one saved product is told the list failed, not handed a shorter one")
    func oneUnreachableFailsTheList() async {
        let user = User()
        await user.losesSignal()

        #expect(await user.products(withIds: [1, 8]) == .failure(.unavailable))
    }

    @Test("The user gets a saved list longer than a page back in full")
    func longerThanAPage() async {
        let user = User()

        let products = await user.products(withIds: Array(1...8).reversed())

        #expect(products.success?.map(\.id.rawValue) == Array(1...8).reversed())
    }

    @Test("The user gets a saved list far longer than the shop is asked about at once back whole, and in order")
    func longerThanTheShopIsAskedAtOnce() async {
        let many = (1...60).map { CatalogItem(id: $0, title: "Product \($0)", category: "beauty") }
        let user = User(shopSells: many)

        let wanted = Array((1...60).reversed())
        let products = await user.products(withIds: wanted)

        #expect(products.success?.map(\.id.rawValue) == wanted)
    }
}
