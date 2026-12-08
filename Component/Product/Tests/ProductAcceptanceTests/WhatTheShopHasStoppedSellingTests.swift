import Testing
import Product

@Suite("What the shop has stopped selling")
struct WhatTheShopHasStoppedSellingTests {
    private func userOfAShopThatHasStoppedSellingSomething() -> User {
        User(shopSells: [
            CatalogItem(id: 1, title: "Still Sold", category: "beauty", stock: 4),
            CatalogItem(id: 2, title: "Back Soon", category: "beauty", stock: 0),
            CatalogItem(id: 3, title: "Gone For Good", category: "beauty", stock: 0, willRestock: false)
        ])
    }

    @Test("The user browsing the shelf does not find what the shop has stopped selling")
    func notWhenBrowsing() async {
        let user = userOfAShopThatHasStoppedSellingSomething()

        #expect(await user.browse(page: 0, pageSize: 30).success?.map(\.title) == ["Still Sold", "Back Soon"])
    }

    @Test("The user opening a category does not find what the shop has stopped selling")
    func notInACategory() async throws {
        let user = userOfAShopThatHasStoppedSellingSomething()
        let beauty = try #require(await user.categories().success?.first { $0.id.rawValue == "beauty" })

        #expect(await user.browse(beauty).success?.map(\.title) == ["Still Sold", "Back Soon"])
    }

    @Test("The user searching by name for what the shop has stopped selling gets no results")
    func notInSearchResults() async {
        let user = userOfAShopThatHasStoppedSellingSomething()

        #expect(await user.search("Gone For Good").success == [])
    }

    @Test("The user following a link to what the shop has stopped selling finds its page gone, not an offer nobody can take")
    func itsPageIsGone() async {
        let user = userOfAShopThatHasStoppedSellingSomething()

        #expect(await user.open(productId: 3) == .failure(.notFound))
        #expect(await user.open(productId: 2).success?.title == "Back Soon")
    }

    @Test("The user looking up by id what the shop has stopped selling gets nothing back, which is how a list learns it has gone")
    func aListTheShopperAlreadyHoldsIsToldNothing() async {
        let user = userOfAShopThatHasStoppedSellingSomething()

        let products = await user.products(withIds: [2, 3])

        #expect(products.success?.map(\.title) == ["Back Soon"])
    }

    @Test("The user is still shown something merely out of stock, because it is still sold")
    func outOfStockIsNotGone() async {
        let user = userOfAShopThatHasStoppedSellingSomething()

        let backSoon = await user.browse(page: 0, pageSize: 30).success?.first { $0.title == "Back Soon" }

        #expect(backSoon?.availability == .outOfStock)
    }
}
