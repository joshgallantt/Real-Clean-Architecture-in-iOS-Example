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
@Suite("Searching while an answer is late")
struct SearchingWhileAnAnswerIsLateTests {
    private let clock = TestClock()
    private let pause: Duration = .milliseconds(300)
    private let browseCatalog = SpyBrowseCatalogUseCaseThatWaits()

    private func makeViewModel() -> SearchingViewModel {
        SearchingViewModel(
            viewSearchHistory: StubViewSearchHistoryUseCase(),
            clearSearchHistory: SpyClearSearchHistoryUseCase(),
            browseCatalog: browseCatalog,
            trackElementView: SpyTrackElementViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase(),
            clock: clock
        )
    }

    @Test("An answer to what was typed before changes nothing while the newer search is still being answered")
    func aLateAnswerToAnOlderQueryChangesNothing() async {
        let viewModel = makeViewModel()
        viewModel.queryChanged("lip")
        await clock.sleepBegins()
        await clock.advance(by: pause)
        await browseCatalog.asked(1)
        let older = viewModel.inFlight
        viewModel.queryChanged("lipstick")
        await clock.sleepBegins()
        await clock.advance(by: pause)
        await browseCatalog.asked(2)

        browseCatalog.answer(.success([.ordinary(id: 1)]), toAsk: 1)
        await older?.value

        #expect(viewModel.isSuggesting)
        #expect(viewModel.suggestions.isEmpty)

        browseCatalog.answer(.success([.ordinary(id: 2)]), toAsk: 2)
        await viewModel.inFlight?.value

        #expect(viewModel.isSuggesting == false)
        #expect(viewModel.suggestions.map(\.id) == [pid(2)])
    }

    @Test("Clearing the query while a search is being answered stops the spinner and shows nothing when the answer lands")
    func clearingTheQueryDropsTheAnswerOnItsWay() async {
        let viewModel = makeViewModel()
        viewModel.queryChanged("lip")
        await clock.sleepBegins()
        await clock.advance(by: pause)
        await browseCatalog.asked(1)
        let older = viewModel.inFlight

        viewModel.queryChanged("")

        #expect(viewModel.isSuggesting == false)

        browseCatalog.answer(.success([.ordinary(id: 1)]), toAsk: 1)
        await older?.value

        #expect(viewModel.suggestions.isEmpty)
    }
}
