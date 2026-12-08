import Product
import ProductTestSupport
import SnackbarUITestSupport
import SnapshotTestSupport
import SwiftUI
import Testing
import Tracking
import TrackingTestSupport
import WishlistTestSupport
@testable import WishlistUI
@testable import WishlistUITestSupport
import SnapshotTesting

@MainActor
@Test("A shopper who has saved nothing is told what saving is for")
func anEmptyWishlistExplainsItself() {
    let list = SavedProductsListView(
        viewModel: SavedProductsViewModel(
            observeWishlist: StubObserveWishlistUseCase(),
            lookUpProducts: SpyLookUpProductsUseCase(),
            setProductIsWishlisted: SpySetProductIsWishlistedUseCase(),
            navigation: SpyWishlistNavigation(),
            snackbarPresenter: SpySnackbarPresenting(),
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementView: SpyTrackElementViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase(),
            pageSize: 30
        ),
        title: "Saved",
        emptyTitle: "Nothing saved yet",
        emptyIcon: "heart",
        emptyMessage: "Tap the heart on anything you want to come back to.",
        listContext: WishlistTrackingPlan.faves,
        accessory: { _ in AnyView(EmptyView()) },
        leadingAccessory: { _ in AnyView(EmptyView()) }
    )

    assertSnapshots(
        of: list,
        layout: .device(config: .iPhone13),
        fileID: #fileID,
        file: #filePath,
        testName: #function,
        line: #line,
        column: #column
    )
}
