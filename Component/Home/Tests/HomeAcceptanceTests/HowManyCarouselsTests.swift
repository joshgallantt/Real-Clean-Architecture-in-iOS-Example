import Foundation
import Testing
import Product
import Home

@MainActor
@Suite("How many carousels, and which categories")
struct HowManyCarouselsTests {
    @Test("The user sees a carousel for every category when exactly 5 qualify")
    func exactlyFiveQualifyingCategories() async {
        let user = User()
        let categories: [ProductCategory] = [.beauty, .fragrances, .furniture, .kitchen, .sports]
        for category in categories {
            user.sells(category, products(1...6, category: category.id.rawValue))
        }

        await user.opensHome()

        #expect(Set(user.carouselsShown.map(\.category.id)) == Set(categories.map(\.id)))
        #expect(user.carouselsShown.count == 5)
    }

    @Test("The user sees one carousel per category that exists, and nothing more, when fewer than 5 qualify")
    func fewerThanFiveQualifyingCategories() async {
        let user = User()
        user.sells(.beauty, products(1...6, category: "beauty"))

        await user.opensHome()

        #expect(user.carouselsShown.count == 1)
        #expect(user.carouselsShown.first?.category.name == "Beauty")
        #expect(!user.homeCouldNotBeDrawn)
    }

    @Test("The user sees only 5 carousels, each a real category, when more than 5 qualify")
    func moreThanFiveQualifyingCategories() async {
        let user = User()
        let categories: [ProductCategory] = [.beauty, .fragrances, .furniture, .kitchen, .sports, .toys, .books]
        for category in categories {
            user.sells(category, products(1...10, category: category.id.rawValue))
        }

        await user.opensHome()

        #expect(user.carouselsShown.count == 5)
        let shown = Set(user.carouselsShown.map(\.category.id))
        #expect(shown.count == 5)
        #expect(shown.isSubset(of: Set(categories.map(\.id))))
    }

    @Test("The user still sees 5 carousels when a category falls short and another remains to try")
    func aShortfallIsBackfilledByAnotherCategory() async {
        let user = User()
        let qualifying: [ProductCategory] = [.beauty, .fragrances, .furniture, .kitchen, .sports]
        for category in qualifying {
            user.sells(category, products(1...10, category: category.id.rawValue))
        }
        user.sells(.toys, products(1...3, category: "toys"))

        await user.opensHome()

        #expect(user.carouselsShown.count == 5)
        #expect(Set(user.carouselsShown.map(\.category.id)) == Set(qualifying.map(\.id)))
    }

    @Test("The user whose Home has 5 carousels has not made the shop answer for a category Home did not need")
    func neverAsksAboutMoreCategoriesThanItNeeded() async {
        let user = User()
        let categories: [ProductCategory] = [.beauty, .fragrances, .furniture, .kitchen, .sports, .toys]
        for category in categories {
            user.sells(category, products(1...10, category: category.id.rawValue))
        }

        await user.opensHome()

        #expect(user.carouselsShown.count == 5)
        #expect(user.shop.categoryProductRequests.count == 5)
    }
}
