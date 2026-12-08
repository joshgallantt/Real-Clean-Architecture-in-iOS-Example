import Foundation
import HomeTestSupport
import Product
import Home
import ProductTestSupport
import Tracking
import TrackingTestSupport
@testable import HomeUITestSupport
@testable import HomeUI

@MainActor
final class User {
    private let drawHomeFeed = SpyDrawHomeFeedUseCase()
    let navigation = SpyHomeNavigation()

    private var home: HomeScreenViewModel?
    private var carousels: [HomeCarousel] = []

    func sells(_ category: ProductCategory, _ products: [Product]) {
        carousels.append(HomeCarousel(category: category, products: products))
        drawHomeFeed.result = .success(HomeFeed(carousels: carousels)!)
    }

    func theShopCannotDrawAFeed() {
        drawHomeFeed.result = .failure(.unavailable)
    }

    @discardableResult
    func opensHome() async -> User {
        let viewModel = home ?? HomeScreenViewModel(
            drawHomeFeed: drawHomeFeed,
            navigation: navigation,
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementView: SpyTrackElementViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase()
        )
        home = viewModel
        await viewModel.onAppear()
        return self
    }

    func selects(_ product: Product) {
        for carousel in carouselsShown {
            if let index = carousel.products.firstIndex(of: product) {
                home?.didSelect(product, in: .list(HomeTrackingPlan.screen, HomeTrackingPlan.list(carousel), index: index))
                return
            }
        }
    }

    func tapsViewAll(for category: ProductCategory) {
        guard let carousel = carouselsShown.first(where: { $0.category.id == category.id }) else { return }
        home?.didTapViewAll(for: carousel, in: TrackingContext.screen(HomeTrackingPlan.screen))
    }

    func triesAgain() async {
        home?.didTapRetry(in: TrackingContext.screen(HomeTrackingPlan.screen))
        await home?.inFlight?.value
    }

    var carouselsShown: [HomeCarousel] {
        guard let home, case .loaded(let feed) = home.state else { return [] }
        return feed.carousels
    }

    var isOfferedAnotherGo: Bool {
        guard let home else { return false }
        if case .error = home.state { return true }
        return false
    }

    var drawAttempts: Int { drawHomeFeed.callCount }
}
