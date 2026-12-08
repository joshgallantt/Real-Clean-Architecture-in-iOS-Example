import Foundation
import Testing
import Product
import Home

@MainActor
@Suite("When the shop cannot answer", .serialized)
struct WhenTheShopCannotAnswerTests {
    @Test("The user is told Home could not be drawn when the shop cannot be reached at all")
    func cannotReachTheShop() async {
        let user = User()
        user.shop.cannotBeReached = true

        await user.opensHome()

        #expect(user.carouselsShown.isEmpty)
        #expect(user.homeCouldNotBeDrawn)
    }

    @Test("The user is told Home could not be drawn, not shown an empty one, when every category tried fails to load")
    func everyCategoryTriedFailsToLoad() async {
        let user = User()
        user.sells(.beauty, products(1...5, category: "beauty"))
        user.sells(.fragrances, products(101...105, category: "fragrances"))
        user.shop.makeUnreachable(CategoryID(rawValue: "beauty"))
        user.shop.makeUnreachable(CategoryID(rawValue: "fragrances"))

        await user.opensHome()

        #expect(user.carouselsShown.isEmpty)
        #expect(user.homeCouldNotBeDrawn)
    }

    @Test("The user is told Home could not be drawn when the shop has no categories at all")
    func noCategoriesAtAll() async {
        let user = User()

        await user.opensHome()

        #expect(user.carouselsShown.isEmpty)
        #expect(user.homeCouldNotBeDrawn)
    }

    @Test("The user still sees the categories that loaded when one category fails to load")
    func oneCategoryFailingLeavesTheRest() async {
        let user = User()
        user.sells(.beauty, products(1...5, category: "beauty"))
        user.sells(.fragrances, products(101...105, category: "fragrances"))
        user.shop.makeUnreachable(CategoryID(rawValue: "fragrances"))

        await user.opensHome()

        #expect(user.carouselsShown.map(\.category.name) == ["Beauty"])
        #expect(!user.homeCouldNotBeDrawn)
    }

    @Test("The user is told Home could not be drawn when the only category never clears the floor")
    func fallingShortOfTheFloorLeavesNothingToDraw() async {
        let user = User()
        user.sells(.beauty, products(1...3, category: "beauty"))

        await user.opensHome()

        #expect(user.carouselsShown.isEmpty)
        #expect(user.homeCouldNotBeDrawn)
    }

    @Test("The user is told Home could not be drawn when one category fails and the other falls short of the floor")
    func oneFailureAmongShortfallsLeavesNothingToDraw() async {
        let user = User()
        user.sells(.beauty, products(1...5, category: "beauty"))
        user.sells(.fragrances, products(101...103, category: "fragrances"))
        user.shop.makeUnreachable(CategoryID(rawValue: "beauty"))

        await user.opensHome()

        #expect(user.carouselsShown.isEmpty)
        #expect(user.homeCouldNotBeDrawn)
    }
}
