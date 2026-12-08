import Foundation
import ProductTestSupport
import Testing
import Product
import Home

@MainActor
@Suite("What counts as a carousel")
struct WhatCountsAsACarouselTests {
    @Test(
        "The user sees a carousel only for a category with at least 5 products, and never more than 10 in it",
        arguments: [
            (available: 0, expectedShown: nil),
            (available: 4, expectedShown: nil),
            (available: 5, expectedShown: 5),
            (available: 6, expectedShown: 6),
            (available: 10, expectedShown: 10),
            (available: 15, expectedShown: 10)
        ] as [(available: Int, expectedShown: Int?)]
    )
    func floorAndCap(_ example: (available: Int, expectedShown: Int?)) async {
        let user = User()
        let stock = example.available > 0 ? products(1...example.available, category: "beauty") : []
        user.sells(.beauty, stock)

        await user.opensHome()

        if let expectedShown = example.expectedShown {
            #expect(user.carouselsShown.count == 1)
            #expect(user.carouselsShown.first?.products.count == expectedShown)
            #expect(!user.homeCouldNotBeDrawn)
        } else {
            #expect(user.carouselsShown.isEmpty)
            #expect(user.homeCouldNotBeDrawn)
        }
    }

    @Test("The user still sees a product that is merely out of stock, marked as such")
    func outOfStockStillAppears() async {
        let user = User()
        var items = products(1...5, category: "beauty")
        items[0] = Product.fixture(id: 1, category: "beauty", availability: .outOfStock)
        user.sells(.beauty, items)

        await user.opensHome()

        #expect(user.carouselsShown.first?.products.count == 5)
        #expect(user.carouselsShown.first?.products.first?.availability == .outOfStock)
    }

    @Test("The user who reaches a carousel's cap has not made the shop send a second page of that category")
    func reachingTheCapDoesNotAskForASecondPage() async {
        let user = User()
        user.sells(.beauty, products(1...20, category: "beauty"))

        await user.opensHome()

        #expect(user.carouselsShown.first?.products.count == 10)
        #expect(user.shop.categoryProductRequests.filter { $0 == CategoryID(rawValue: "beauty") }.count == 1)
    }
}
