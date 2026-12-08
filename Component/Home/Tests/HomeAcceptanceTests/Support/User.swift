import Foundation
import Product
import Home
import HomeDI
import ProductTestSupport

@MainActor
final class User {
    let shop = Shop()
    private let di: HomeDI

    init() {
        di = HomeDI(
            browseCatalog: DefaultBrowseCatalogUseCase(productRepository: shop),
            browseCategories: DefaultBrowseCategoriesUseCase(productRepository: shop)
        )
    }

    func sells(_ category: ProductCategory, _ products: [Product]) {
        shop.sell(category, products)
    }

    private var feed: HomeFeed?
    private(set) var homeCouldNotBeDrawn = false

    @discardableResult
    func opensHome() async -> User {
        switch await di.drawHomeFeedUseCase() {
        case .success(let feed):
            self.feed = feed
            homeCouldNotBeDrawn = false
        case .failure:
            self.feed = nil
            homeCouldNotBeDrawn = true
        }
        return self
    }

    var carouselsShown: [HomeCarousel] { feed?.carousels ?? [] }
}
