import Foundation
import Testing
import Product
@testable import HomeUITestSupport
import Home

@MainActor
@Suite("What a shopper can do from a carousel")
struct WhatAShopperCanDoTests {
    @Test("The user who taps a product in a carousel opens its details")
    func tappingAProductOpensIt() async throws {
        let user = User()
        user.sells(.beauty, products(1...5, category: "beauty"))
        await user.opensHome()
        let product = try #require(user.carouselsShown.first?.products.first)

        user.selects(product)

        #expect(user.navigation.openedProducts == [product.id])
    }
}
