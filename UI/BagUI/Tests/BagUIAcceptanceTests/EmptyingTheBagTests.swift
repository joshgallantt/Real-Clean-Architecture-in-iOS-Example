import BagTestSupport
import Foundation
import ProductTestSupport
import Testing
import Tracking
import Bag
import Money
import Product
@testable import BagUITestSupport
@testable import BagUI

@MainActor
@Suite("Emptying the bag", .serialized)
struct EmptyingTheBagTests {
    @Test("The user empties their whole bag and it is empty, and worth nothing at all")
    func removesEverything() async {
        let shop = FakeShop(
            bag: Bag(items: [oneJustAdded(1, price: 9.99), oneJustAdded(2, price: 5)]),
            catalog: [.ordinary(id: 1), .stocked(id: 2, price: 5)]
        )
        let user = User(shop: shop)
        let viewModel = user.bagScreen
        await viewModel.onAppear()

        viewModel.didRemoveEverything(in: inTheBag)
        await viewModel.inFlight?.value

        #expect(shop.currentBag.isEmpty)
        #expect(viewModel.rows.isEmpty)
        #expect(viewModel.isEmpty)
        #expect(viewModel.total == nil)
    }

    @Test("The user who empties a bag the shop had changed has nothing kept once they have left")
    func removesEverythingFromAChangedBag() async {
        let shop = FakeShop(
            bag: Bag(items: [oneJustAdded(1, price: 9.99), oneJustAdded(2, price: 5)]),
            catalog: [.stocked(id: 1, price: 12.99), .soldOut(id: 2)]
        )
        let user = User(shop: shop)
        let viewModel = user.bagScreen
        await viewModel.onAppear()

        viewModel.didRemoveEverything(in: inTheBag)
        await viewModel.inFlight?.value
        viewModel.didDisappear()

        #expect(viewModel.isEmpty)
        #expect(shop.currentBag.isEmpty)
    }

    @Test("The user who empties a bag that is already empty asks nothing of anybody")
    func removingEverythingFromNothing() async {
        let shop = FakeShop(bag: Bag(items: []), catalog: [])
        let user = User(shop: shop)
        let viewModel = user.bagScreen
        await viewModel.onAppear()

        viewModel.didRemoveEverything(in: inTheBag)
        await viewModel.inFlight?.value

        #expect(shop.currentBag.isEmpty)
        #expect(shop.lookups.isEmpty)
    }
}

private let inTheBag = TrackingContext.screen("bag")
