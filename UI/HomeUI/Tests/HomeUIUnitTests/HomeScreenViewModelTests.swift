import Foundation
import HomeTestSupport
import ProductTestSupport
import Testing
import Tracking
import TrackingTestSupport
import Product
import Home
@testable import HomeUI
@testable import HomeUITestSupport

@MainActor
@Suite("The home screen")
struct HomeScreenViewModelTests {
    private func makeViewModel(
        drawHomeFeed: SpyDrawHomeFeedUseCase,
        navigation: SpyHomeNavigation
    ) -> HomeScreenViewModel {
        HomeScreenViewModel(
            drawHomeFeed: drawHomeFeed,
            navigation: navigation,
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementView: SpyTrackElementViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase()
        )
    }

    @Test("Before anything is asked of the shop, Home is loading")
    func startsLoading() {
        #expect(makeViewModel(drawHomeFeed: SpyDrawHomeFeedUseCase(), navigation: SpyHomeNavigation()).state == .loading)
    }

    @Test("Appearing shows what the draw succeeded with")
    func appearingShowsWhatWasDrawn() async {
        let drawHomeFeed = SpyDrawHomeFeedUseCase()
        let carousel = HomeCarousel(category: .beauty, products: products(1...6, category: "beauty", availability: .inStock(remaining: 10)))
        drawHomeFeed.result = .success(HomeFeed(carousels: [carousel])!)
        let viewModel = makeViewModel(drawHomeFeed: drawHomeFeed, navigation: SpyHomeNavigation())

        await viewModel.onAppear()

        #expect(viewModel.state.carousels == [carousel])
    }

    @Test("Appearing when the draw fails leaves Home with nothing to show")
    func appearingWhenTheDrawFailsShowsError() async {
        let drawHomeFeed = SpyDrawHomeFeedUseCase()
        drawHomeFeed.result = .failure(.unavailable)
        let viewModel = makeViewModel(drawHomeFeed: drawHomeFeed, navigation: SpyHomeNavigation())

        await viewModel.onAppear()

        #expect(viewModel.state == .error)
    }

    @Test("Appearing again once something has already loaded asks nothing more")
    func appearingAgainOnceLoadedAsksNothingMore() async {
        let drawHomeFeed = SpyDrawHomeFeedUseCase()
        let carousel = HomeCarousel(category: .beauty, products: products(1...5, category: "beauty", availability: .inStock(remaining: 10)))
        drawHomeFeed.result = .success(HomeFeed(carousels: [carousel])!)
        let viewModel = makeViewModel(drawHomeFeed: drawHomeFeed, navigation: SpyHomeNavigation())
        await viewModel.onAppear()

        await viewModel.onAppear()

        #expect(drawHomeFeed.callCount == 1)
    }

    @Test("Appearing again after Home had nothing to draw asks the shop again")
    func appearingAgainAfterNothingToDrawAsksAgain() async {
        let drawHomeFeed = SpyDrawHomeFeedUseCase()
        drawHomeFeed.result = .failure(.unavailable)
        let viewModel = makeViewModel(drawHomeFeed: drawHomeFeed, navigation: SpyHomeNavigation())
        await viewModel.onAppear()

        await viewModel.onAppear()

        #expect(drawHomeFeed.callCount == 2)
    }

    @Test("Trying again asks for another draw, and what succeeds this time is shown")
    func retryingAsksAgainAndShowsWhatSucceeds() async {
        let drawHomeFeed = SpyDrawHomeFeedUseCase()
        drawHomeFeed.result = .failure(.unavailable)
        let viewModel = makeViewModel(drawHomeFeed: drawHomeFeed, navigation: SpyHomeNavigation())
        await viewModel.onAppear()
        let carousel = HomeCarousel(category: .beauty, products: products(1...5, category: "beauty", availability: .inStock(remaining: 10)))
        drawHomeFeed.result = .success(HomeFeed(carousels: [carousel])!)

        viewModel.didTapRetry(in: TrackingContext.screen(HomeTrackingPlan.screen))
        await viewModel.inFlight?.value

        #expect(drawHomeFeed.callCount == 2)
        #expect(viewModel.state.carousels == [carousel])
    }

    @Test("Selecting a product opens its details")
    func selectingAProductOpensItsDetails() async {
        let navigation = SpyHomeNavigation()
        let viewModel = makeViewModel(drawHomeFeed: SpyDrawHomeFeedUseCase(), navigation: navigation)
        let product = Product.ordinary(id: 1)
        let carousel = HomeCarousel(category: .beauty, products: [product])

        viewModel.didSelect(product, in: .list(HomeTrackingPlan.screen, HomeTrackingPlan.list(carousel), index: 0))

        #expect(navigation.openedProducts == [pid(1)])
    }

    @Test("Tapping View All opens that category's own results")
    func tappingViewAllOpensThatCategorysOwnResults() async {
        let navigation = SpyHomeNavigation()
        let viewModel = makeViewModel(drawHomeFeed: SpyDrawHomeFeedUseCase(), navigation: navigation)
        let carousel = HomeCarousel(category: .fragrances, products: products(101...105, category: "fragrances", availability: .inStock(remaining: 10)))

        viewModel.didTapViewAll(for: carousel, in: TrackingContext.screen(HomeTrackingPlan.screen))

        #expect(navigation.openedCatalogs == [.category(.fragrances)])
    }
}
