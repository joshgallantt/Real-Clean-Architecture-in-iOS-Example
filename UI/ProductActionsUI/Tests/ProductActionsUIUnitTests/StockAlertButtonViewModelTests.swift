import AuthUITestSupport
import Foundation
import ProductTestSupport
import SnackbarUITestSupport
import StockAlertTestSupport
import TestClock
import Testing
import Tracking
import TrackingTestSupport
import Product
@testable import ProductActionsUI
import SnackbarUI
import StockAlert

@MainActor
@Suite("The stock alert bell")
struct StockAlertButtonViewModelTests {
    private func makeViewModel(
        product: Product,
        observeProductHasStockAlert: StubObserveProductHasStockAlertUseCase,
        setProductStockAlert: SetProductStockAlertUseCase,
        authPresenter: SpyAuthPresenting,
        snackbarPresenter: SpySnackbarPresenting
    ) async -> StockAlertButtonViewModel {
        let viewModel = StockAlertButtonViewModel(
            product: product,
            observeProductHasStockAlert: observeProductHasStockAlert,
            setProductStockAlert: setProductStockAlert,
            authPresenter: authPresenter,
            snackbarPresenter: snackbarPresenter,
            trackElementView: SpyTrackElementViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase()
        )
        viewModel.onAppear()
        await until { viewModel.isWaiting == observeProductHasStockAlert.isOn }
        return viewModel
    }

    @Test("Whether the bell shows waiting follows what the use case already says")
    func isWaitingFollowsTheUseCase() async {
        let viewModel = await makeViewModel(
            product: .ordinary(id: 1),
            observeProductHasStockAlert: StubObserveProductHasStockAlertUseCase(true),
            setProductStockAlert: SpySetProductStockAlertUseCase(),
            authPresenter: SpyAuthPresenting(onSignIn: {}),
            snackbarPresenter: SpySnackbarPresenting()
        )

        #expect(viewModel.isWaiting)
    }

    @Test("Tapping while not on the list asks to be put on it")
    func tapWhenNotWaitingAsksToBeAdded() async {
        let setProductStockAlert = SpySetProductStockAlertUseCase()
        let viewModel = await makeViewModel(
            product: .ordinary(id: 1),
            observeProductHasStockAlert: StubObserveProductHasStockAlertUseCase(false),
            setProductStockAlert: setProductStockAlert,
            authPresenter: SpyAuthPresenting(onSignIn: {}),
            snackbarPresenter: SpySnackbarPresenting()
        )

        viewModel.didTap(in: .screen("product_details"))
        await viewModel.inFlight?.value

        #expect(setProductStockAlert.calls.map(\.productId) == [pid(1)])
        #expect(setProductStockAlert.calls.map(\.isOn) == [true])
    }

    @Test("Tapping while already on the list asks to come off it")
    func tapWhenWaitingAsksToBeRemoved() async {
        let setProductStockAlert = SpySetProductStockAlertUseCase()
        let viewModel = await makeViewModel(
            product: .ordinary(id: 1),
            observeProductHasStockAlert: StubObserveProductHasStockAlertUseCase(true),
            setProductStockAlert: setProductStockAlert,
            authPresenter: SpyAuthPresenting(onSignIn: {}),
            snackbarPresenter: SpySnackbarPresenting()
        )

        viewModel.didTap(in: .screen("product_details"))
        await viewModel.inFlight?.value

        #expect(setProductStockAlert.calls.map(\.isOn) == [false])
    }

    @Test("A second tap while the first is still being answered is ignored")
    func aSecondTapWhileBeingAnsweredIsIgnored() async {
        let observeProductHasStockAlert = StubObserveProductHasStockAlertUseCase(false)
        let setProductStockAlert = SpySetProductStockAlertUseCaseThatWaits()
        let viewModel = await makeViewModel(
            product: .ordinary(id: 1),
            observeProductHasStockAlert: observeProductHasStockAlert,
            setProductStockAlert: setProductStockAlert,
            authPresenter: SpyAuthPresenting(onSignIn: {}),
            snackbarPresenter: SpySnackbarPresenting()
        )

        viewModel.didTap(in: .screen("product_details"))
        await setProductStockAlert.asked(1)
        viewModel.didTap(in: .screen("product_details"))
        observeProductHasStockAlert.send(true)
        setProductStockAlert.answer(.success(()), toAsk: 1)
        await viewModel.inFlight?.value
        await until { viewModel.isWaiting }

        #expect(setProductStockAlert.calls.map(\.isOn) == [true])
        #expect(viewModel.isWaiting == true)
    }

    @Test("Once the first tap is answered, the next one is a new decision, so it ends where it started")
    func tappingAgainOnceAnsweredEndsWhereItStarted() async {
        let observeProductHasStockAlert = StubObserveProductHasStockAlertUseCase(false)
        let setProductStockAlert = SpySetProductStockAlertUseCase()
        setProductStockAlert.onSuccess = { observeProductHasStockAlert.send($0) }
        let viewModel = await makeViewModel(
            product: .ordinary(id: 1),
            observeProductHasStockAlert: observeProductHasStockAlert,
            setProductStockAlert: setProductStockAlert,
            authPresenter: SpyAuthPresenting(onSignIn: {}),
            snackbarPresenter: SpySnackbarPresenting()
        )

        viewModel.didTap(in: .screen("product_details"))
        await viewModel.inFlight?.value
        await until { viewModel.isWaiting }
        viewModel.didTap(in: .screen("product_details"))
        await viewModel.inFlight?.value
        await until { !viewModel.isWaiting }

        #expect(setProductStockAlert.calls.map(\.isOn) == [true, false])
        #expect(viewModel.isWaiting == false)
    }

    @Test("Removing while a tap is still being answered is ignored")
    func removingWhileBeingAnsweredIsIgnored() async {
        let setProductStockAlert = SpySetProductStockAlertUseCaseThatWaits()
        let viewModel = await makeViewModel(
            product: .ordinary(id: 1),
            observeProductHasStockAlert: StubObserveProductHasStockAlertUseCase(false),
            setProductStockAlert: setProductStockAlert,
            authPresenter: SpyAuthPresenting(onSignIn: {}),
            snackbarPresenter: SpySnackbarPresenting()
        )

        viewModel.didTap(in: .screen("product_details"))
        await setProductStockAlert.asked(1)
        viewModel.didTapRemove(in: .screen("product_details"))
        setProductStockAlert.answer(.success(()), toAsk: 1)
        await viewModel.inFlight?.value

        #expect(setProductStockAlert.calls.map(\.isOn) == [true])
    }

    @Test("Removing after a tap has been answered still takes it off, whatever the bell says")
    func removeAfterATapStillTurnsItOff() async {
        let observeProductHasStockAlert = StubObserveProductHasStockAlertUseCase(false)
        let setProductStockAlert = SpySetProductStockAlertUseCase()
        setProductStockAlert.onSuccess = { observeProductHasStockAlert.send($0) }
        let viewModel = await makeViewModel(
            product: .ordinary(id: 1),
            observeProductHasStockAlert: observeProductHasStockAlert,
            setProductStockAlert: setProductStockAlert,
            authPresenter: SpyAuthPresenting(onSignIn: {}),
            snackbarPresenter: SpySnackbarPresenting()
        )

        viewModel.didTap(in: .screen("product_details"))
        await viewModel.inFlight?.value
        await until { viewModel.isWaiting }
        viewModel.didTapRemove(in: .screen("product_details"))
        await viewModel.inFlight?.value
        await until { !viewModel.isWaiting }

        #expect(setProductStockAlert.calls.map(\.isOn) == [true, false])
        #expect(viewModel.isWaiting == false)
    }

    @Test("Removing always takes it off the list, whatever the bell currently says")
    func didTapRemoveAlwaysTurnsItOff() async {
        let setProductStockAlert = SpySetProductStockAlertUseCase()
        let viewModel = await makeViewModel(
            product: .ordinary(id: 1),
            observeProductHasStockAlert: StubObserveProductHasStockAlertUseCase(false),
            setProductStockAlert: setProductStockAlert,
            authPresenter: SpyAuthPresenting(onSignIn: {}),
            snackbarPresenter: SpySnackbarPresenting()
        )

        viewModel.didTapRemove(in: .screen("product_details"))
        await viewModel.inFlight?.value

        #expect(setProductStockAlert.calls.map(\.isOn) == [false])
    }

    @Test("Success is confirmed with a snackbar")
    func successShowsASnackbar() async {
        let snackbarPresenter = SpySnackbarPresenting()
        let viewModel = await makeViewModel(
            product: .ordinary(id: 1),
            observeProductHasStockAlert: StubObserveProductHasStockAlertUseCase(false),
            setProductStockAlert: SpySetProductStockAlertUseCase(),
            authPresenter: SpyAuthPresenting(onSignIn: {}),
            snackbarPresenter: snackbarPresenter
        )

        viewModel.didTap(in: .screen("product_details"))
        await viewModel.inFlight?.value

        #expect(snackbarPresenter.shown.first?.title == "You're on the List")
    }

    @Test("A guest is asked to sign in, and the ask resumes once they have")
    func guestIsAskedThenResumes() async {
        let setProductStockAlert = SpySetProductStockAlertUseCase()
        setProductStockAlert.result = .failure(.unauthenticated)
        let authPresenter = SpyAuthPresenting(onSignIn: { setProductStockAlert.result = .success(()) })
        authPresenter.signsIn = true
        let viewModel = await makeViewModel(
            product: .ordinary(id: 1),
            observeProductHasStockAlert: StubObserveProductHasStockAlertUseCase(false),
            setProductStockAlert: setProductStockAlert,
            authPresenter: authPresenter,
            snackbarPresenter: SpySnackbarPresenting()
        )

        viewModel.didTap(in: .screen("product_details"))
        await viewModel.inFlight?.value

        #expect(authPresenter.timesAsked == 1)
        #expect(setProductStockAlert.calls.count == 2)
        #expect(setProductStockAlert.calls.map(\.isOn) == [true, true])
    }

    @Test("A guest who backs out is not left thinking they are on the list")
    func guestWhoBacksOutIsNotOnTheList() async {
        let setProductStockAlert = SpySetProductStockAlertUseCase()
        setProductStockAlert.result = .failure(.unauthenticated)
        let authPresenter = SpyAuthPresenting(onSignIn: {})
        authPresenter.signsIn = false
        let snackbarPresenter = SpySnackbarPresenting()
        let viewModel = await makeViewModel(
            product: .ordinary(id: 1),
            observeProductHasStockAlert: StubObserveProductHasStockAlertUseCase(false),
            setProductStockAlert: setProductStockAlert,
            authPresenter: authPresenter,
            snackbarPresenter: snackbarPresenter
        )

        viewModel.didTap(in: .screen("product_details"))
        await viewModel.inFlight?.value

        #expect(setProductStockAlert.calls.count == 1)
        #expect(snackbarPresenter.shown.isEmpty)
    }
}
