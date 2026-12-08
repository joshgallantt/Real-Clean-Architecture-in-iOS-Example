import Foundation
import Testing
import Product
@testable import HomeUITestSupport

@MainActor
@Suite("Seeing all of a category", .serialized)
struct SeeingAllOfACategoryTests {
    @Test("The user who taps View All opens that category's results, not another's")
    func viewAllOpensItsOwnCategory() async {
        let user = User()
        user.sells(.beauty, products(1...5, category: "beauty"))
        user.sells(.fragrances, products(101...105, category: "fragrances"))
        await user.opensHome()

        user.tapsViewAll(for: .fragrances)

        #expect(user.navigation.openedCatalogs == [.category(.fragrances)])
    }

    @Test("The user is offered a working View All button by every carousel shown")
    func everyCarouselOffersViewAll() async {
        let user = User()
        user.sells(.beauty, products(1...5, category: "beauty"))
        user.sells(.fragrances, products(101...105, category: "fragrances"))
        user.sells(.furniture, products(201...206, category: "furniture"))
        await user.opensHome()

        for category in [ProductCategory.beauty, .fragrances, .furniture] {
            user.tapsViewAll(for: category)
        }

        #expect(user.navigation.openedCatalogs == [.category(.beauty), .category(.fragrances), .category(.furniture)])
    }

    @Test("The user who taps View All does not change what Home itself is showing")
    func viewAllDoesNotChangeHome() async {
        let user = User()
        user.sells(.beauty, products(1...5, category: "beauty"))
        await user.opensHome()
        let before = user.carouselsShown

        user.tapsViewAll(for: .beauty)

        #expect(user.carouselsShown == before)
    }
}
