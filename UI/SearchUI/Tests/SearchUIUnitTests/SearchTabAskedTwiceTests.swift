import Foundation
import ProductTestSupport
import SearchHistoryTestSupport
import SnackbarUITestSupport
import Testing
import Tracking
import TrackingTestSupport
import Product
@testable import SearchUI
import SnackbarUI

@MainActor
@Suite("The search tab, asked twice at once")
struct SearchTabAskedTwiceTests {
    private let browseCategories = SpyBrowseCategoriesUseCaseThatWaits()
    private let snackbar = SpySnackbarPresenting()
    private let context = TrackingContext.screen(SearchTrackingPlan.screen)

    private func makeViewModel() -> SearchTabScreenViewModel {
        SearchTabScreenViewModel(
            browseCategories: browseCategories,
            recordSearch: SpyRecordSearchUseCase(),
            snackbarPresenter: snackbar,
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementView: SpyTrackElementViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase(),
            trackEvent: SpyTrackEventUseCase()
        )
    }

    @Test("Appearing again while the categories are being asked for asks once and complains once")
    func appearingAgainWhileAskingAsksOnce() async {
        let viewModel = makeViewModel()
        let context = context
        let appearing = Task { await viewModel.onAppear(in: context) }
        await browseCategories.asked(1)

        await viewModel.onAppear(in: context)
        browseCategories.answer(.failure(.unavailable), toAsk: 1)
        await appearing.value

        #expect(browseCategories.callCount == 1)
        #expect(snackbar.shown.count == 1)
    }

    @Test("Trying again once the first ask has failed asks again, and shows what comes back")
    func retryingAfterAFailureAsksAgain() async {
        let category = ProductCategory(id: CategoryID(rawValue: "beauty"), name: "Beauty")
        let viewModel = makeViewModel()
        let context = context
        let appearing = Task { await viewModel.onAppear(in: context) }
        await browseCategories.asked(1)
        browseCategories.answer(.failure(.unavailable), toAsk: 1)
        await appearing.value

        snackbar.shown.last?.action?.handler()
        await browseCategories.asked(2)
        browseCategories.answer(.success([category]), toAsk: 2)
        await viewModel.inFlight?.value

        #expect(viewModel.categories == [category])
    }
}
