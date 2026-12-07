import ProductTestSupport
import SnackbarUITestSupport
import Foundation
import TestClock
import Tracking
import TrackingTestSupport
import Product
import Wishlist
import WishlistTestSupport
@testable import WishlistUI
@testable import WishlistUITestSupport

@MainActor
final class AKeeper {
    private let wishlist = StubObserveWishlistUseCase()
    private var kept: [ProductID] = []
    let shop = FakeLookUpProductsUseCase()
    let snackbars = SpySnackbarPresenting()

    private(set) lazy var list = SavedProductsViewModel(
        observeWishlist: wishlist,
        lookUpProducts: shop,
        setProductIsWishlisted: SpySetProductIsWishlistedUseCase(),
        navigation: SpyWishlistNavigation(),
        snackbarPresenter: snackbars,
        trackScreenView: SpyTrackScreenViewUseCase(),
        trackElementView: SpyTrackElementViewUseCase(),
        trackElementInteraction: SpyTrackElementInteractionUseCase(),
        pageSize: pageSize
    )

    var pageSize = 30

    func keeps(_ ids: Int...) {
        keep(ids.map(pid))
    }

    func keeps(idsUpTo count: Int) {
        keep((1...count).map(pid))
    }

    func stopsKeeping(_ ids: Int...) {
        let dropped = Set(ids.map(pid))
        keep(kept.filter { !dropped.contains($0) })
    }

    private func keep(_ ids: [ProductID]) {
        kept = ids
        wishlist.send(.holding(ids))
    }

    func settle() async {
        let list = list
        let keeping = kept.count
        await until { list.savedCount == keeping && !list.isLoading && !list.isLoadingMore }
        await list.inFlight?.value
    }
}
