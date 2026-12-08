import Foundation
import ProductTestSupport
import SnackbarUITestSupport
import TestClock
import Testing
import Tracking
import TrackingTestSupport
import Product
import StockAlert
import StockAlertTestSupport
@testable import StockAlertUI
@testable import StockAlertUITestSupport
import SnackbarUI

@MainActor
@Suite("A list built from what the shop says about a shopper's stock alerts")
struct StockAlertProductsViewModelTests {
    private let viewStockAlertProducts = SpyViewStockAlertProductsUseCase()
    private let observeStockAlerts = StubObserveStockAlertsUseCase()
    private let setProductStockAlert = SpySetProductStockAlertUseCase()
    private let snackbar = SpySnackbarPresenting()
    private let tab = TrackingContext.screen("wishlist")

    private func makeViewModel() -> StockAlertProductsViewModel {
        makeViewModel(loadingWith: viewStockAlertProducts, clearingWith: setProductStockAlert)
    }

    private func makeViewModel(
        loadingWith viewStockAlertProducts: ViewStockAlertProductsUseCase,
        clearingWith setProductStockAlert: SetProductStockAlertUseCase
    ) -> StockAlertProductsViewModel {
        StockAlertProductsViewModel(
            viewStockAlertProducts: viewStockAlertProducts,
            observeStockAlerts: observeStockAlerts,
            setProductStockAlert: setProductStockAlert,
            navigation: SpyStockAlertNavigation(),
            snackbarPresenter: snackbar,
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementView: SpyTrackElementViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase()
        )
    }

    @Test("Appearing shows whatever the load returns, in the order it returns it")
    func appearingShowsWhatLoadReturns() async {
        viewStockAlertProducts.result = .success([.ordinary(id: 2), .soldOut(id: 1)])
        let viewModel = makeViewModel()

        await viewModel.onAppear(in: tab)

        #expect(viewModel.products.map(\.id) == [pid(2), pid(1)])
        #expect(viewModel.count == 2)
        #expect(viewModel.isEmpty == false)
    }

    @Test("A change in what was asked reloads the list")
    func aChangeReloadsTheList() async {
        viewStockAlertProducts.result = .success([])
        let viewModel = makeViewModel()
        await viewModel.onAppear(in: tab)
        let loadsSoFar = viewStockAlertProducts.callCount

        viewStockAlertProducts.result = .success([.ordinary(id: 1)])
        observeStockAlerts.send(StockAlerts(items: [StockAlert(productId: pid(1), dateAdded: Date())]))
        await until { viewModel.products.map(\.id) == [pid(1)] }

        #expect(viewStockAlertProducts.callCount > loadsSoFar)
    }

    @Test("The same alerts reported twice reload only once")
    func theSameAlertsTwiceReloadOnce() async {
        let viewModel = makeViewModel()
        await viewModel.onAppear(in: tab)
        let same = StockAlerts(items: [StockAlert(productId: pid(1), dateAdded: Date())])
        viewStockAlertProducts.result = .success([.ordinary(id: 1)])
        observeStockAlerts.send(same)
        await until { viewModel.products.map(\.id) == [pid(1)] }
        let loadsSoFar = viewStockAlertProducts.callCount

        observeStockAlerts.send(same)
        viewStockAlertProducts.result = .success([.ordinary(id: 2)])
        observeStockAlerts.send(StockAlerts(items: [StockAlert(productId: pid(2), dateAdded: Date())]))
        await until { viewModel.products.map(\.id) == [pid(2)] }

        #expect(viewStockAlertProducts.callCount == loadsSoFar + 1)
    }

    @Test("A dropped connection leaves the list exactly as it was, rather than emptying it")
    func aDroppedConnectionLeavesTheListAsItWas() async {
        viewStockAlertProducts.result = .success([.ordinary(id: 1)])
        let viewModel = makeViewModel()
        await viewModel.onAppear(in: tab)

        viewStockAlertProducts.result = .failure(.unavailable)
        await viewModel.onAppear(in: tab)

        #expect(viewModel.products.map(\.id) == [pid(1)])
    }

    @Test("A dropped connection is reported as the stock alerts not loading")
    func aDroppedConnectionIsReportedWithItsOwnTitle() async {
        viewStockAlertProducts.result = .failure(.unavailable)
        let viewModel = makeViewModel()

        await viewModel.onAppear(in: tab)

        #expect(snackbar.shown.first?.title == "Stock Alerts Won't Load")
    }

    @Test("Clearing turns off every alert currently on the list, back or not")
    func clearingTakesEverythingOnTheList() async {
        viewStockAlertProducts.result = .success([.ordinary(id: 2), .soldOut(id: 1)])
        let viewModel = makeViewModel()
        await viewModel.onAppear(in: tab)

        viewModel.didConfirmClear(in: tab)
        await viewModel.inFlight?.value

        #expect(setProductStockAlert.calls.map(\.productId) == [pid(2), pid(1)])
        #expect(setProductStockAlert.calls.allSatisfy { $0.isOn == false })
    }

    @Test("Clearing again while the first clear is still being answered asks nothing more")
    func clearingTwiceClearsOnce() async {
        viewStockAlertProducts.result = .success([.ordinary(id: 1)])
        let clearing = SpySetProductStockAlertUseCaseThatWaits()
        let viewModel = makeViewModel(loadingWith: viewStockAlertProducts, clearingWith: clearing)
        await viewModel.onAppear(in: tab)

        viewModel.didConfirmClear(in: tab)
        await clearing.asked(1)
        viewModel.didConfirmClear(in: tab)
        clearing.answer(.success(()), toAsk: 1)
        await viewModel.inFlight?.value

        #expect(clearing.calls.map(\.productId) == [pid(1)])
    }

    @Test("Once a clear has been answered, the list can be cleared again")
    func clearingAgainAfterTheAnswer() async {
        viewStockAlertProducts.result = .success([.ordinary(id: 1)])
        let clearing = SpySetProductStockAlertUseCaseThatWaits()
        let viewModel = makeViewModel(loadingWith: viewStockAlertProducts, clearingWith: clearing)
        await viewModel.onAppear(in: tab)
        viewModel.didConfirmClear(in: tab)
        await clearing.asked(1)
        clearing.answer(.failure(.unauthenticated), toAsk: 1)
        await viewModel.inFlight?.value

        viewModel.didConfirmClear(in: tab)
        await clearing.asked(2)
        clearing.answer(.success(()), toAsk: 2)
        await viewModel.inFlight?.value

        #expect(clearing.calls.map(\.productId) == [pid(1), pid(1)])
    }

    @Test("A load that answers late does not replace what a newer load already showed")
    func aLateAnswerDoesNotReplaceANewerOne() async {
        let loading = SpyViewStockAlertProductsUseCaseThatWaits()
        let viewModel = makeViewModel(loadingWith: loading, clearingWith: setProductStockAlert)
        let tab = tab
        let appearing = Task { await viewModel.onAppear(in: tab) }
        await loading.asked(1)

        observeStockAlerts.send(StockAlerts(items: [StockAlert(productId: pid(2), dateAdded: Date())]))
        await loading.asked(2)
        loading.answer(.success([.ordinary(id: 2)]), toAsk: 2)
        await until { viewModel.products.map(\.id) == [pid(2)] }
        loading.answer(.success([.ordinary(id: 1)]), toAsk: 1)
        await appearing.value

        #expect(viewModel.products.map(\.id) == [pid(2)])
        #expect(viewModel.isLoading == false)
    }

    @Test("Clearing an empty list asks nothing of anybody")
    func clearingAnEmptyListAsksNothing() async {
        let viewModel = makeViewModel()
        await viewModel.onAppear(in: tab)

        viewModel.didConfirmClear(in: tab)
        await viewModel.inFlight?.value

        #expect(setProductStockAlert.calls.isEmpty)
    }
}
