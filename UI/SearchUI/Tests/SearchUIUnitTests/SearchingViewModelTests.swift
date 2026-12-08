import Foundation
import ProductTestSupport
import SearchHistoryTestSupport
import TestClock
import Testing
import Tracking
import TrackingTestSupport
import Product
import SearchHistory
@testable import SearchUI

@MainActor
@Suite("Searching")
struct SearchingViewModelTests {
    private let clock = TestClock()
    private let pause: Duration = .milliseconds(300)

    private func makeViewModel(
        viewSearchHistory: StubViewSearchHistoryUseCase,
        clearSearchHistory: SpyClearSearchHistoryUseCase,
        browseCatalog: SpyBrowseCatalogUseCase
    ) -> SearchingViewModel {
        SearchingViewModel(
            viewSearchHistory: viewSearchHistory,
            clearSearchHistory: clearSearchHistory,
            browseCatalog: browseCatalog,
            trackElementView: SpyTrackElementViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase(),
            clock: clock
        )
    }

    @Test("Appearing shows whatever history is already there")
    func appearingShowsHistory() async {
        let viewSearchHistory = StubViewSearchHistoryUseCase()
        viewSearchHistory.history = SearchHistory(terms: [SearchTerm("lipstick")!])
        let viewModel = makeViewModel(
            viewSearchHistory: viewSearchHistory,
            clearSearchHistory: SpyClearSearchHistoryUseCase(),
            browseCatalog: SpyBrowseCatalogUseCase()
        )

        await viewModel.onAppear()

        #expect(viewModel.history.terms == [SearchTerm("lipstick")!])
    }

    @Test("A blank query has no suggestions and asks the shop nothing")
    func blankQueryHasNoSuggestions() {
        let browseCatalog = SpyBrowseCatalogUseCase()
        let viewModel = makeViewModel(
            viewSearchHistory: StubViewSearchHistoryUseCase(),
            clearSearchHistory: SpyClearSearchHistoryUseCase(),
            browseCatalog: browseCatalog
        )

        viewModel.queryChanged("   ")

        #expect(viewModel.suggestions.isEmpty)
        #expect(browseCatalog.queries.isEmpty)
    }

    @Test("Typing something searches the catalog for it, after a short pause")
    func typingSearchesAfterAPause() async {
        let browseCatalog = SpyBrowseCatalogUseCase()
        browseCatalog.result = .success([.ordinary(id: 1)])
        let viewModel = makeViewModel(
            viewSearchHistory: StubViewSearchHistoryUseCase(),
            clearSearchHistory: SpyClearSearchHistoryUseCase(),
            browseCatalog: browseCatalog
        )

        viewModel.queryChanged("lipstick")
        await clock.sleepBegins()
        #expect(browseCatalog.queries.isEmpty)
        await clock.advance(by: pause)
        await viewModel.inFlight?.value

        #expect(browseCatalog.queries.map(\.filter) == [.search(SearchTerm("lipstick")!)])
        #expect(viewModel.suggestions.map(\.id) == [pid(1)])
    }

    @Test("Typing again before the pause is up cancels the search that was waiting")
    func retypingCancelsThePendingSearch() async {
        let browseCatalog = SpyBrowseCatalogUseCase()
        browseCatalog.result = .success([.ordinary(id: 1)])
        let viewModel = makeViewModel(
            viewSearchHistory: StubViewSearchHistoryUseCase(),
            clearSearchHistory: SpyClearSearchHistoryUseCase(),
            browseCatalog: browseCatalog
        )

        viewModel.queryChanged("lip")
        viewModel.queryChanged("lipstick")
        await clock.sleepBegins()
        await clock.sleepBegins()
        await clock.advance(by: pause)
        await viewModel.inFlight?.value

        #expect(browseCatalog.queries.map(\.filter) == [.search(SearchTerm("lipstick")!)])
    }

    @Test("Clearing history empties it, both what is stored and what is shown")
    func clearingHistoryEmptiesIt() {
        let viewSearchHistory = StubViewSearchHistoryUseCase()
        viewSearchHistory.history = SearchHistory(terms: [SearchTerm("lipstick")!])
        let clearSearchHistory = SpyClearSearchHistoryUseCase()
        let viewModel = makeViewModel(
            viewSearchHistory: viewSearchHistory,
            clearSearchHistory: clearSearchHistory,
            browseCatalog: SpyBrowseCatalogUseCase()
        )

        viewSearchHistory.history = SearchHistory(terms: [])
        viewModel.clearHistory(in: TrackingContext.screen(SearchTrackingPlan.screen))

        #expect(clearSearchHistory.callCount == 1)
        #expect(viewModel.history.isEmpty)
    }
}
