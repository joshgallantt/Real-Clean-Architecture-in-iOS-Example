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
@Suite("Catalog results")
struct CatalogResultsViewModelTests {
    private func makeViewModel(
        filter: CatalogFilter,
        browseCatalog: SpyBrowseCatalogUseCase,
        snackbar: SpySnackbarPresenting
    ) -> CatalogResultsViewModel {
        CatalogResultsViewModel(
            filter: filter,
            browseCatalog: browseCatalog,
            snackbarPresenter: snackbar,
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementView: SpyTrackElementViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase()
        )
    }

    @Test("Browsing everything is titled for that, not for the absence of a category")
    func titleForAll() {
        #expect(makeViewModel(filter: .all, browseCatalog: SpyBrowseCatalogUseCase(), snackbar: SpySnackbarPresenting()).title == "All Products")
    }

    @Test("A search is titled by what was searched for")
    func titleForSearch() {
        let viewModel = makeViewModel(
            filter: .search(SearchTerm("lipstick")!),
            browseCatalog: SpyBrowseCatalogUseCase(),
            snackbar: SpySnackbarPresenting()
        )
        #expect(viewModel.title == "lipstick")
        #expect(viewModel.emptySearchText == "lipstick")
    }

    @Test("A category is titled by its own name, and has no search text to fall back on")
    func titleForCategory() {
        let category = ProductCategory(id: CategoryID(rawValue: "beauty"), name: "Beauty")
        let viewModel = makeViewModel(
            filter: .category(category),
            browseCatalog: SpyBrowseCatalogUseCase(),
            snackbar: SpySnackbarPresenting()
        )
        #expect(viewModel.title == "Beauty")
        #expect(viewModel.emptySearchText == nil)
    }

    @Test("Appearing loads the first page for the filter it was given")
    func appearingLoadsTheFirstPage() async {
        let browseCatalog = SpyBrowseCatalogUseCase()
        browseCatalog.result = .success([.ordinary(id: 1)])
        let category = ProductCategory(id: CategoryID(rawValue: "beauty"), name: "Beauty")
        let viewModel = makeViewModel(
            filter: .category(category),
            browseCatalog: browseCatalog,
            snackbar: SpySnackbarPresenting()
        )

        await viewModel.onAppear(in: TrackingContext.screen(SearchTrackingPlan.resultsScreen))

        #expect(viewModel.results.map(\.id) == [pid(1)])
        #expect(browseCatalog.queries.map(\.filter) == [.category(category)])
        #expect(browseCatalog.queries.map(\.page) == [0])
    }

    @Test("Appearing again once something has already loaded loads nothing more")
    func appearingAgainLoadsNothingMore() async {
        let browseCatalog = SpyBrowseCatalogUseCase()
        browseCatalog.result = .success([.ordinary(id: 1)])
        let viewModel = makeViewModel(filter: .all, browseCatalog: browseCatalog, snackbar: SpySnackbarPresenting())
        await viewModel.onAppear(in: TrackingContext.screen(SearchTrackingPlan.resultsScreen))

        await viewModel.onAppear(in: TrackingContext.screen(SearchTrackingPlan.resultsScreen))

        #expect(browseCatalog.queries.count == 1)
    }

    @Test("Loading more asks for the next page and adds to what is already shown")
    func loadingMoreAsksForTheNextPage() async {
        let browseCatalog = SpyBrowseCatalogUseCase()
        let fullFirstPage = (1...30).map { Product.ordinary(id: $0) }
        browseCatalog.result = .success(fullFirstPage)
        let viewModel = makeViewModel(filter: .all, browseCatalog: browseCatalog, snackbar: SpySnackbarPresenting())
        await viewModel.onAppear(in: TrackingContext.screen(SearchTrackingPlan.resultsScreen))
        browseCatalog.result = .success([.ordinary(id: 31)])

        await viewModel.loadMore(in: TrackingContext.screen(SearchTrackingPlan.resultsScreen))

        #expect(browseCatalog.queries.map(\.page) == [0, 1])
        #expect(viewModel.results.count == 31)
        #expect(viewModel.results.last?.id == pid(31))
    }

    @Test("A page that comes back short of a full page is the last one, so there is no more to load")
    func aShortPageMeansNoMore() async {
        let browseCatalog = SpyBrowseCatalogUseCase()
        browseCatalog.result = .success([.ordinary(id: 1)])
        let viewModel = makeViewModel(filter: .all, browseCatalog: browseCatalog, snackbar: SpySnackbarPresenting())
        await viewModel.onAppear(in: TrackingContext.screen(SearchTrackingPlan.resultsScreen))

        await viewModel.loadMore(in: TrackingContext.screen(SearchTrackingPlan.resultsScreen))

        #expect(browseCatalog.queries.count == 1)
    }

    @Test("A shop that cannot be reached offers to try again")
    func failureOffersRetry() async {
        let browseCatalog = SpyBrowseCatalogUseCase()
        browseCatalog.result = .failure(.unavailable)
        let snackbar = SpySnackbarPresenting()
        let viewModel = makeViewModel(filter: .all, browseCatalog: browseCatalog, snackbar: snackbar)

        await viewModel.onAppear(in: TrackingContext.screen(SearchTrackingPlan.resultsScreen))

        #expect(viewModel.results.isEmpty)
        #expect(snackbar.shown.first?.title == "Nothing's Loading")
    }
}
