import BagTestSupport
import Foundation
import ProductTestSupport
import Testing
import Tracking
import Bag
import Product
@testable import BagUITestSupport
@testable import BagUI

@MainActor
@Suite("Going from the bag to a product", .serialized)
struct GoingFromTheBagToAProductTests {
    private let navigation = SpyBagNavigation()

    @Test("The user who taps a line in the bag opens that product")
    func tappingABagLine() async {
        let shop = FakeShop(bag: Bag(items: [bagItem(1, price: 9.99)]), catalog: [.fixture(id: 1)])
        let user = User(shop: shop, navigation: navigation)
        let viewModel = user.bagScreen
        await viewModel.onAppear()

        viewModel.didTapRow(viewModel.rows[0], in: inTheBag)

        #expect(navigation.openedProducts.map(\.id) == [pid(1)])
    }

    @Test("The user who taps something that sold out opens it — it is coming back, and the page is where you wait")
    func tappingSomethingSoldOut() async {
        let shop = FakeShop(
            bag: Bag(items: [bagItem(1, price: 9.99)]),
            catalog: [.fixture(id: 1, availability: .outOfStock)]
        )
        let user = User(shop: shop, navigation: navigation)
        let viewModel = user.bagScreen
        await viewModel.onAppear()

        viewModel.didTapRow(viewModel.changes[0], in: inTheBag)

        #expect(navigation.openedProducts.map(\.id) == [pid(1)])
    }

    @Test("The user who taps something repriced opens it, because that is where they go to think again")
    func tappingSomethingRepriced() async {
        let shop = FakeShop(
            bag: Bag(items: [bagItem(1, price: 9.99)]),
            catalog: [.fixture(id: 1, price: 12.99)]
        )
        let user = User(shop: shop, navigation: navigation)
        let viewModel = user.bagScreen
        await viewModel.onAppear()

        viewModel.didTapRow(viewModel.changes[0], in: inTheBag)

        #expect(navigation.openedProducts.map(\.id) == [pid(1)])
    }
}

private let inTheBag = TrackingContext.screen("bag")
