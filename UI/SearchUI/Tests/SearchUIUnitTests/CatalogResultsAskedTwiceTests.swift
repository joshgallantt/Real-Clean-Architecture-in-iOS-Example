import Foundation
import ProductTestSupport
import SnackbarUITestSupport
import Testing
import Tracking
import TrackingTestSupport
import Product
@testable import SearchUI
import SnackbarUI

@MainActor
@Suite("Catalog results, asked twice at once")
struct CatalogResultsAskedTwiceTests {
    private let browseCatalog = SpyBrowseCatalogUseCaseThatWaits()
    private let snackbar = SpySnackbarPresenting()
    private let context = TrackingContext.screen(SearchTrackingPlan.resultsScreen)

    private func makeViewModel() -> CatalogResultsViewModel {
        CatalogResultsViewModel(
            filter: .all,
            browseCatalog: browseCatalog,
            snackbarPresenter: snackbar,
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementView: SpyTrackElementViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase()
        )
    }

    @Test("Appearing again while the first page is being asked for asks once")
    func appearingAgainWhileAskingAsksOnce() async {
        let viewModel = makeViewModel()
        let context = context
        let appearing = Task { await viewModel.onAppear(in: context) }
        await browseCatalog.asked(1)

        await viewModel.onAppear(in: context)
        browseCatalog.answer(.success([.ordinary(id: 1)]), toAsk: 1)
        await appearing.value

        #expect(browseCatalog.queries.map(\.page) == [0])
        #expect(viewModel.results.map(\.id) == [pid(1)])
    }

    @Test("Scrolling to the end while a failed page is being tried again adds that page once")
    func loadingMoreWhileRetryingAddsThePageOnce() async {
        let viewModel = makeViewModel()
        let context = context
        let appearing = Task { await viewModel.onAppear(in: context) }
        await browseCatalog.asked(1)
        browseCatalog.answer(.success((1...30).map { Product.ordinary(id: $0) }), toAsk: 1)
        await appearing.value
        let more = Task { await viewModel.loadMore(in: context) }
        await browseCatalog.asked(2)
        browseCatalog.answer(.failure(.unavailable), toAsk: 2)
        await more.value

        snackbar.shown.last?.action?.handler()
        await browseCatalog.asked(3)
        await viewModel.loadMore(in: context)
        browseCatalog.answer(.success((31...60).map { Product.ordinary(id: $0) }), toAsk: 3)
        await viewModel.inFlight?.value

        #expect(browseCatalog.queries.map(\.page) == [0, 1, 1])
        #expect(viewModel.results.map(\.id) == (1...60).map { pid($0) })
    }
}
