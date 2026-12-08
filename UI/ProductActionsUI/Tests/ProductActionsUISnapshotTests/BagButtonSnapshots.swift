import Bag
import BagTestSupport
import Foundation
import Money
import Product
import SnackbarUITestSupport
import SnapshotTestSupport
import SwiftUI
import TestClock
import Testing
import Tracking
import TrackingTestSupport
import SnapshotTesting
@testable import ProductActionsUI
@testable import ProductActionsUITestSupport

@MainActor
@Test("The add-to-bag button invites a first tap when nothing is in the bag")
func theBagButtonInvitesAFirstTap() {
    let button = BagButtonView(
        viewModel: BagButtonViewModel(
            product: aProduct(),
            observeBag: StubObserveBagUseCase(Bag(items: [])),
            setBagItem: SpySetBagItemUseCase(),
            navigation: SpyProductActionsNavigation(),
            snackbarPresenter: SpySnackbarPresenting(),
            trackElementView: SpyTrackElementViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase(),
            trackEvent: SpyTrackEventUseCase()
        )
    )

    assertSnapshots(of: button.frame(width: 200), layout: .sizeThatFits, fileID: #fileID, file: #filePath, testName: #function, line: #line, column: #column)
}

@MainActor
@Test("The button shows the count once something is in the bag")
func theBagButtonShowsTheCount() async {
    let viewModel = BagButtonViewModel(
        product: aProduct(),
        observeBag: StubObserveBagUseCase(Bag(items: [BagItem(productId: ProductID(rawValue: 1), quantity: 3, lastKnownPrice: Money(amount: 24.99, currency: .usd), dateAdded: .distantPast)])),
        setBagItem: SpySetBagItemUseCase(),
        navigation: SpyProductActionsNavigation(),
        snackbarPresenter: SpySnackbarPresenting(),
        trackElementView: SpyTrackElementViewUseCase(),
        trackElementInteraction: SpyTrackElementInteractionUseCase(),
        trackEvent: SpyTrackEventUseCase()
    )
    viewModel.onAppear()
    await until { viewModel.quantity == 3 }
    let button = BagButtonView(viewModel: viewModel)

    assertSnapshots(of: button.frame(width: 200), layout: .sizeThatFits, fileID: #fileID, file: #filePath, testName: #function, line: #line, column: #column)
}

private func aProduct() -> Product {
    Product(
        id: ProductID(rawValue: 1),
        title: "Kettle",
        description: "A kettle that boils water.",
        category: CategoryID(rawValue: "home"),
        price: Money(amount: 24.99, currency: .usd),
        rating: 4.5,
        availability: .inStock(remaining: 5),
        brand: "Acme",
        thumbnail: "",
        images: []
    )
}
