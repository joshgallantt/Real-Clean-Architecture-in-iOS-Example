import BagTestSupport
import Foundation
import ProductTestSupport
import SnackbarUITestSupport
import TestClock
import Testing
import Tracking
import TrackingTestSupport
import Bag
import Money
import Product
@testable import ProductActionsUI
@testable import ProductActionsUITestSupport
import SnackbarUI

@MainActor
@Suite("The bag button")
struct BagButtonViewModelTests {
    private func makeViewModel(
        product: Product,
        observeBag: StubObserveBagUseCase,
        setBagItem: SpySetBagItemUseCase,
        navigation: SpyProductActionsNavigation,
        snackbarPresenter: SpySnackbarPresenting
    ) async -> BagButtonViewModel {
        let viewModel = BagButtonViewModel(
            product: product,
            observeBag: observeBag,
            setBagItem: setBagItem,
            navigation: navigation,
            snackbarPresenter: snackbarPresenter,
            trackElementView: SpyTrackElementViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase(),
            trackEvent: SpyTrackEventUseCase()
        )
        viewModel.onAppear()
        await until { viewModel.quantity == observeBag.bag.quantity(of: product.id) }
        return viewModel
    }

    @Test("The count shown is how many of this product the bag holds, whatever else is in it")
    func quantityFollowsTheBag() async {
        let bag = Bag(items: [
            BagItem(productId: pid(1), quantity: 3, lastKnownPrice: Money(amount: 5, currency: .usd), dateAdded: .distantPast),
            BagItem(productId: pid(2), quantity: 7, lastKnownPrice: Money(amount: 5, currency: .usd), dateAdded: .distantPast)
        ])
        let viewModel = await makeViewModel(
            product: .ordinary(id: 1),
            observeBag: StubObserveBagUseCase(bag),
            setBagItem: SpySetBagItemUseCase(),
            navigation: SpyProductActionsNavigation(),
            snackbarPresenter: SpySnackbarPresenting()
        )

        #expect(viewModel.quantity == 3)
    }

    @Test("Tapping adds exactly one of the product, at its price, to the bag")
    func tappingAddsOneAtItsPrice() async {
        let setBagItem = SpySetBagItemUseCase()
        let viewModel = await makeViewModel(
            product: .ordinary(id: 1),
            observeBag: StubObserveBagUseCase(Bag(items: [])),
            setBagItem: setBagItem,
            navigation: SpyProductActionsNavigation(),
            snackbarPresenter: SpySnackbarPresenting()
        )

        viewModel.didTap(in: .screen("product_details"))

        #expect(setBagItem.calls.map(\.productId) == [pid(1)])
        #expect(setBagItem.calls.map(\.quantity) == [1])
    }

    @Test("Tapping tells the shopper it is in the bag, with somewhere to go and see it")
    func tappingShowsASnackbarThatOpensTheBag() async {
        let navigation = SpyProductActionsNavigation()
        let snackbarPresenter = SpySnackbarPresenting()
        let viewModel = await makeViewModel(
            product: .ordinary(id: 1),
            observeBag: StubObserveBagUseCase(Bag(items: [])),
            setBagItem: SpySetBagItemUseCase(),
            navigation: navigation,
            snackbarPresenter: snackbarPresenter
        )

        viewModel.didTap(in: .screen("product_details"))

        #expect(snackbarPresenter.shown.first?.title == "In the Bag")
        snackbarPresenter.shown.first?.action?.handler()
        #expect(navigation.switchedToBagTab)
    }

    @Test("A bag button can never put in something the shop cannot supply")
    func neverAddsWhatCannotBeSupplied() async {
        let setBagItem = SpySetBagItemUseCase()
        let snackbarPresenter = SpySnackbarPresenting()
        let viewModel = await makeViewModel(
            product: .soldOut(id: 1),
            observeBag: StubObserveBagUseCase(Bag(items: [])),
            setBagItem: setBagItem,
            navigation: SpyProductActionsNavigation(),
            snackbarPresenter: snackbarPresenter
        )

        viewModel.didTap(in: .screen("product_details"))

        #expect(setBagItem.calls.isEmpty)
        #expect(snackbarPresenter.shown.isEmpty)
    }
}
