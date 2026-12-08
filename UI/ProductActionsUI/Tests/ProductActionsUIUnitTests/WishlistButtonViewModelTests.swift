import AuthUITestSupport
import Foundation
import ProductTestSupport
import SnackbarUITestSupport
import TestClock
import Testing
import Tracking
import TrackingTestSupport
import Product
import WishlistTestSupport
@testable import ProductActionsUI
import SnackbarUI
import Wishlist

@MainActor
@Suite("The wishlist heart")
struct WishlistButtonViewModelTests {
    private func makeViewModel(
        product: Product = .fixture(id: 1),
        observeProductIsWishlisted: StubObserveProductIsWishlistedUseCase = StubObserveProductIsWishlistedUseCase(),
        setProductIsWishlisted: SetProductIsWishlistedUseCase = SpySetProductIsWishlistedUseCase(),
        authPresenter: SpyAuthPresenting = SpyAuthPresenting(),
        snackbarPresenter: SpySnackbarPresenting = SpySnackbarPresenting()
    ) async -> WishlistButtonViewModel {
        let viewModel = WishlistButtonViewModel(
            product: product,
            observeProductIsWishlisted: observeProductIsWishlisted,
            setProductIsWishlisted: setProductIsWishlisted,
            authPresenter: authPresenter,
            snackbarPresenter: snackbarPresenter,
            trackElementView: SpyTrackElementViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase(),
            trackEvent: SpyTrackEventUseCase()
        )
        viewModel.onAppear()
        await until { viewModel.isInWishlist == observeProductIsWishlisted.isWishlisted }
        return viewModel
    }

    @Test("Whether the heart is filled follows what the use case already says")
    func isInWishlistFollowsTheUseCase() async {
        let viewModel = await makeViewModel(observeProductIsWishlisted: StubObserveProductIsWishlistedUseCase(true))

        #expect(viewModel.isInWishlist)
    }

    @Test("Tapping while not saved saves it")
    func tappingWhenNotSavedSavesIt() async {
        let setProductIsWishlisted = SpySetProductIsWishlistedUseCase()
        let viewModel = await makeViewModel(
            product: .fixture(id: 1),
            setProductIsWishlisted: setProductIsWishlisted
        )

        viewModel.didTap(in: .screen("product_details"))
        await viewModel.inFlight?.value

        #expect(setProductIsWishlisted.calls.map(\.productId) == [pid(1)])
        #expect(setProductIsWishlisted.calls.map(\.isWishlisted) == [true])
    }

    @Test("Tapping while already saved unsaves it")
    func tappingWhenSavedUnsavesIt() async {
        let setProductIsWishlisted = SpySetProductIsWishlistedUseCase()
        let viewModel = await makeViewModel(
            product: .fixture(id: 1),
            observeProductIsWishlisted: StubObserveProductIsWishlistedUseCase(true),
            setProductIsWishlisted: setProductIsWishlisted
        )

        viewModel.didTap(in: .screen("product_details"))
        await viewModel.inFlight?.value

        #expect(setProductIsWishlisted.calls.map(\.isWishlisted) == [false])
    }

    @Test("A second tap while the first is still being answered is ignored")
    func aSecondTapWhileBeingAnsweredIsIgnored() async {
        let observeProductIsWishlisted = StubObserveProductIsWishlistedUseCase()
        let setProductIsWishlisted = SpySetProductIsWishlistedUseCaseThatWaits()
        let viewModel = await makeViewModel(
            product: .fixture(id: 1),
            observeProductIsWishlisted: observeProductIsWishlisted,
            setProductIsWishlisted: setProductIsWishlisted
        )

        viewModel.didTap(in: .screen("product_details"))
        await setProductIsWishlisted.asked(1)
        viewModel.didTap(in: .screen("product_details"))
        observeProductIsWishlisted.send(true)
        setProductIsWishlisted.answer(.success(()), toAsk: 1)
        await viewModel.inFlight?.value
        await until { viewModel.isInWishlist }

        #expect(setProductIsWishlisted.calls.map(\.isWishlisted) == [true])
        #expect(viewModel.isInWishlist == true)
    }

    @Test("Once the first tap is answered, the next one is a new decision, so it ends where it started")
    func tappingAgainOnceAnsweredEndsWhereItStarted() async {
        let observeProductIsWishlisted = StubObserveProductIsWishlistedUseCase()
        let setProductIsWishlisted = SpySetProductIsWishlistedUseCase()
        setProductIsWishlisted.onSuccess = { observeProductIsWishlisted.send($0) }
        let viewModel = await makeViewModel(
            product: .fixture(id: 1),
            observeProductIsWishlisted: observeProductIsWishlisted,
            setProductIsWishlisted: setProductIsWishlisted
        )

        viewModel.didTap(in: .screen("product_details"))
        await viewModel.inFlight?.value
        await until { viewModel.isInWishlist }
        viewModel.didTap(in: .screen("product_details"))
        await viewModel.inFlight?.value
        await until { !viewModel.isInWishlist }

        #expect(setProductIsWishlisted.calls.map(\.isWishlisted) == [true, false])
        #expect(viewModel.isInWishlist == false)
    }

    @Test("Saving tells the shopper it saved")
    func savingSaysSo() async {
        let snackbarPresenter = SpySnackbarPresenting()
        let viewModel = await makeViewModel(snackbarPresenter: snackbarPresenter)

        viewModel.didTap(in: .screen("product_details"))
        await viewModel.inFlight?.value

        #expect(snackbarPresenter.shown.map(\.title) == ["Saved"])
    }

    @Test("Unsaving tells the shopper it is gone")
    func unsavingSaysSo() async {
        let snackbarPresenter = SpySnackbarPresenting()
        let viewModel = await makeViewModel(
            observeProductIsWishlisted: StubObserveProductIsWishlistedUseCase(true),
            snackbarPresenter: snackbarPresenter
        )

        viewModel.didTap(in: .screen("product_details"))
        await viewModel.inFlight?.value

        #expect(snackbarPresenter.shown.map(\.title) == ["Unsaved"])
    }

    @Test("A guest is asked to sign in, and saving resumes once they have")
    func guestIsAskedThenResumes() async {
        let setProductIsWishlisted = SpySetProductIsWishlistedUseCase()
        setProductIsWishlisted.result = .failure(.unauthenticated)
        let authPresenter = SpyAuthPresenting(onSignIn: { setProductIsWishlisted.result = .success(()) })
        authPresenter.signsIn = true
        let viewModel = await makeViewModel(setProductIsWishlisted: setProductIsWishlisted, authPresenter: authPresenter)

        viewModel.didTap(in: .screen("product_details"))
        await viewModel.inFlight?.value

        #expect(authPresenter.timesAsked == 1)
        #expect(setProductIsWishlisted.calls.count == 2)
    }

    @Test("A guest who backs out of signing in is not left thinking it saved")
    func guestWhoBacksOutIsNotLeftThinkingItSaved() async {
        let setProductIsWishlisted = SpySetProductIsWishlistedUseCase()
        setProductIsWishlisted.result = .failure(.unauthenticated)
        let authPresenter = SpyAuthPresenting()
        authPresenter.signsIn = false
        let snackbarPresenter = SpySnackbarPresenting()
        let viewModel = await makeViewModel(
            setProductIsWishlisted: setProductIsWishlisted,
            authPresenter: authPresenter,
            snackbarPresenter: snackbarPresenter
        )

        viewModel.didTap(in: .screen("product_details"))
        await viewModel.inFlight?.value

        #expect(snackbarPresenter.shown.isEmpty)
    }
}
