import Foundation
import Testing
import Product
import Home

@MainActor
@Suite("The feed groups products by category")
struct TheHomeFeedTests {
    @Test("The user sees carousels grouped by category, not one list mixing every category together")
    func groupsByCategoryNotAList() async {
        let user = User()
        user.sells(.beauty, products(1...6, category: "beauty"))

        await user.opensHome()

        #expect(user.carouselsShown.map(\.category.name) == ["Beauty"])
    }
}
