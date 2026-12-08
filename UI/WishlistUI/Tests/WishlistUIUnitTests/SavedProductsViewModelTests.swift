import Foundation
import ProductTestSupport
import SnackbarUITestSupport
import TestClock
import Testing
import Tracking
import TrackingTestSupport
import Product
import Wishlist
import WishlistTestSupport
@testable import WishlistUI
@testable import WishlistUITestSupport
import SnackbarUI

@MainActor
@Suite("A list of saved ids, filled in from the catalog")
struct SavedProductsViewModelTests {
    private let observeWishlist = StubObserveWishlistUseCase()
    private let lookUpProducts = SpyLookUpProductsUseCase()
    private let setProductIsWishlisted = SpySetProductIsWishlistedUseCase()
    private let snackbar = SpySnackbarPresenting()

    private func makeViewModel(pageSize: Int) -> SavedProductsViewModel {
        makeViewModel(pageSize: pageSize, clearingWith: setProductIsWishlisted)
    }

    private func makeViewModel(
        pageSize: Int,
        clearingWith setProductIsWishlisted: SetProductIsWishlistedUseCase
    ) -> SavedProductsViewModel {
        SavedProductsViewModel(
            observeWishlist: observeWishlist,
            lookUpProducts: lookUpProducts,
            setProductIsWishlisted: setProductIsWishlisted,
            navigation: SpyWishlistNavigation(),
            snackbarPresenter: snackbar,
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementView: SpyTrackElementViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase(),
            pageSize: pageSize
        )
    }

    private func settled(_ viewModel: SavedProductsViewModel) async {
        let observeWishlist = observeWishlist
        await until {
            viewModel.savedCount == observeWishlist.wishlist.items.count
                && !viewModel.isLoading
                && !viewModel.isLoadingMore
        }
        await viewModel.inFlight?.value
    }

    @Test("What a shopper is holding is filled in from the catalog")
    func showsWhatIsHeldFilledIn() async {
        observeWishlist.send(.holding([pid(1), pid(2)]))
        lookUpProducts.result = .success([.ordinary(id: 1), .ordinary(id: 2)])
        let viewModel = makeViewModel(pageSize: 30)

        viewModel.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))
        await settled(viewModel)

        #expect(viewModel.products.map(\.id) == [pid(1), pid(2)])
        #expect(viewModel.savedCount == 2)
    }

    @Test("Holding nothing asks the shop nothing")
    func holdingNothingAsksNothing() async {
        let viewModel = makeViewModel(pageSize: 30)

        viewModel.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))
        #expect(viewModel.isEmpty)

        lookUpProducts.result = .success([.ordinary(id: 1)])
        observeWishlist.send(.holding([pid(1)]))
        await settled(viewModel)

        #expect(lookUpProducts.asked == [[pid(1)]])
    }

    @Test("Something the shop no longer answers about is not shown")
    func discontinuedIsNotShown() async {
        observeWishlist.send(.holding([pid(1), pid(2)]))
        lookUpProducts.result = .success([.ordinary(id: 1)])
        let viewModel = makeViewModel(pageSize: 30)

        viewModel.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))
        await settled(viewModel)

        #expect(viewModel.products.map(\.id) == [pid(1)])
    }

    @Test("The count is what the shopper holds, not what fits on screen")
    func countIsOfEverythingHeldNotJustShown() async {
        observeWishlist.send(.holding((1...5).map(pid)))
        lookUpProducts.result = .success((1...2).map { .ordinary(id: $0) })
        let viewModel = makeViewModel(pageSize: 2)

        viewModel.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))
        await settled(viewModel)

        #expect(viewModel.products.count == 2)
        #expect(viewModel.savedCount == 5)
    }

    @Test("Reaching the end of the list asks for the next page")
    func reachingTheEndAsksForTheNextPage() async {
        observeWishlist.send(.holding((1...5).map(pid)))
        lookUpProducts.result = .success((1...5).map { .ordinary(id: $0) })
        let viewModel = makeViewModel(pageSize: 2)
        viewModel.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))
        await settled(viewModel)

        viewModel.didLayOut(viewModel.products[viewModel.products.count - 1], in: TrackingContext.screen(WishlistTrackingPlan.screen))
        await viewModel.inFlight?.value

        #expect(viewModel.products.count == 4)
    }

    @Test("A dropped connection leaves the list exactly as it was")
    func aDroppedConnectionLeavesTheListAsItWas() async {
        observeWishlist.send(.holding([pid(1)]))
        lookUpProducts.result = .success([.ordinary(id: 1)])
        let viewModel = makeViewModel(pageSize: 30)
        viewModel.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))
        await settled(viewModel)

        observeWishlist.send(.holding([pid(1), pid(2)]))
        lookUpProducts.result = .failure(.unavailable)
        await settled(viewModel)

        #expect(viewModel.products.map(\.id) == [pid(1)])
        #expect(viewModel.isEmpty == false)
    }

    @Test("A dropped connection is reported as the faves not loading")
    func aDroppedConnectionIsReportedWithItsOwnTitle() async {
        observeWishlist.send(.holding([pid(1)]))
        lookUpProducts.result = .failure(.unavailable)
        let viewModel = makeViewModel(pageSize: 30)

        viewModel.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))
        await settled(viewModel)

        #expect(snackbar.shown.first?.title == "Faves Won't Load")
    }

    @Test("Clearing takes away everything currently on the list")
    func clearingTakesEverythingOnTheList() async {
        observeWishlist.send(.holding([pid(1), pid(2)]))
        lookUpProducts.result = .success([.ordinary(id: 1), .ordinary(id: 2)])
        let viewModel = makeViewModel(pageSize: 30)
        viewModel.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))
        await settled(viewModel)

        viewModel.didConfirmClear(in: TrackingContext.screen(WishlistTrackingPlan.screen))
        await viewModel.inFlight?.value

        #expect(setProductIsWishlisted.calls.map(\.productId) == [pid(1), pid(2)])
        #expect(setProductIsWishlisted.calls.allSatisfy { $0.isWishlisted == false })
    }

    @Test("Clearing again while the first clear is still being answered asks nothing more")
    func clearingTwiceClearsOnce() async {
        let screen = TrackingContext.screen(WishlistTrackingPlan.screen)
        observeWishlist.send(.holding([pid(1)]))
        lookUpProducts.result = .success([.ordinary(id: 1)])
        let clearing = SpySetProductIsWishlistedUseCaseThatWaits()
        let viewModel = makeViewModel(pageSize: 30, clearingWith: clearing)
        viewModel.onAppear(in: screen)
        await settled(viewModel)

        viewModel.didConfirmClear(in: screen)
        await clearing.asked(1)
        viewModel.didConfirmClear(in: screen)
        clearing.answer(.success(()), toAsk: 1)
        await viewModel.inFlight?.value

        #expect(clearing.calls.map(\.productId) == [pid(1)])
    }

    @Test("Once a clear has been answered, the list can be cleared again")
    func clearingAgainAfterTheAnswer() async {
        let screen = TrackingContext.screen(WishlistTrackingPlan.screen)
        observeWishlist.send(.holding([pid(1)]))
        lookUpProducts.result = .success([.ordinary(id: 1)])
        let clearing = SpySetProductIsWishlistedUseCaseThatWaits()
        let viewModel = makeViewModel(pageSize: 30, clearingWith: clearing)
        viewModel.onAppear(in: screen)
        await settled(viewModel)
        viewModel.didConfirmClear(in: screen)
        await clearing.asked(1)
        clearing.answer(.failure(.unauthenticated), toAsk: 1)
        await viewModel.inFlight?.value

        viewModel.didConfirmClear(in: screen)
        await clearing.asked(2)
        clearing.answer(.success(()), toAsk: 2)
        await viewModel.inFlight?.value

        #expect(clearing.calls.map(\.productId) == [pid(1), pid(1)])
    }

    @Test("Clearing an empty list asks nothing of anybody")
    func clearingAnEmptyListAsksNothing() async {
        let viewModel = makeViewModel(pageSize: 30)
        viewModel.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))
        await settled(viewModel)

        viewModel.didConfirmClear(in: TrackingContext.screen(WishlistTrackingPlan.screen))
        await viewModel.inFlight?.value

        #expect(setProductIsWishlisted.calls.isEmpty)
    }

    @Test("Something already filled in is not asked about again")
    func doesNotReaskForWhatItHas() async {
        observeWishlist.send(.holding([pid(1)]))
        lookUpProducts.result = .success([.ordinary(id: 1)])
        let viewModel = makeViewModel(pageSize: 30)
        viewModel.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))
        await settled(viewModel)

        observeWishlist.send(.holding([pid(1), pid(2)]))
        lookUpProducts.result = .success([.ordinary(id: 2)])
        await settled(viewModel)

        #expect(lookUpProducts.asked == [[pid(1)], [pid(2)]])
    }

    @Test("Appearing again does not subscribe a second time")
    func appearingAgainDoesNotResubscribe() async {
        observeWishlist.send(.holding([pid(1)]))
        lookUpProducts.result = .success([.ordinary(id: 1)])
        let viewModel = makeViewModel(pageSize: 30)
        viewModel.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))
        await settled(viewModel)

        viewModel.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))
        lookUpProducts.result = .success([.ordinary(id: 2)])
        observeWishlist.send(.holding([pid(1), pid(2)]))
        await settled(viewModel)

        #expect(lookUpProducts.asked == [[pid(1)], [pid(2)]])
    }
}
