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
@Suite("Trying Home again")
struct RetryingHomeTests {
    private let drawHomeFeed = SpyDrawHomeFeedUseCaseThatWaits()
    private let trackElementInteraction = SpyTrackElementInteractionUseCase()
    private let context = TrackingContext.screen(HomeTrackingPlan.screen)

    private func makeViewModelThatFailedToDraw() async -> HomeScreenViewModel {
        let viewModel = HomeScreenViewModel(
            drawHomeFeed: drawHomeFeed,
            navigation: SpyHomeNavigation(),
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementView: SpyTrackElementViewUseCase(),
            trackElementInteraction: trackElementInteraction
        )
        let appearing = Task { await viewModel.onAppear() }
        await drawHomeFeed.asked(1)
        drawHomeFeed.answer(.failure(.unavailable), toAsk: 1)
        await appearing.value
        return viewModel
    }

    @Test("Trying again keeps saying what went wrong until the shop answers")
    func retryingKeepsTheErrorUntilAnswered() async {
        let carousel = HomeCarousel(category: .beauty, products: products(1...5, category: "beauty", availability: .inStock(remaining: 10)))
        let viewModel = await makeViewModelThatFailedToDraw()

        viewModel.didTapRetry(in: context)
        await drawHomeFeed.asked(2)

        #expect(viewModel.state == .error)

        drawHomeFeed.answer(.success(HomeFeed(carousels: [carousel])!), toAsk: 2)
        await viewModel.inFlight?.value

        #expect(viewModel.state.carousels == [carousel])
    }

    @Test("Tapping to try again a second time while the first is being answered asks once")
    func aSecondRetryWhileDrawingIsIgnored() async {
        let viewModel = await makeViewModelThatFailedToDraw()

        viewModel.didTapRetry(in: context)
        await drawHomeFeed.asked(2)
        let retrying = viewModel.inFlight
        viewModel.didTapRetry(in: context)
        drawHomeFeed.answer(.failure(.unavailable), toAsk: 2)
        await retrying?.value

        #expect(trackElementInteraction.events.count == 1)
        #expect(drawHomeFeed.callCount == 2)
        #expect(viewModel.state == .error)
    }

    @Test("Appearing again while Home is being drawn asks once")
    func appearingAgainWhileDrawingAsksOnce() async {
        let viewModel = await makeViewModelThatFailedToDraw()

        viewModel.didTapRetry(in: context)
        await drawHomeFeed.asked(2)
        let retrying = viewModel.inFlight
        await viewModel.onAppear()
        drawHomeFeed.answer(.failure(.unavailable), toAsk: 2)
        await retrying?.value

        #expect(drawHomeFeed.callCount == 2)
    }
}
