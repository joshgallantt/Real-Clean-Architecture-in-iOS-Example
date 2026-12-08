import MoneyTestSupport
import BagTestSupport
import Foundation
import ProductTestSupport
import Settings
import SettingsTestSupport
import TestClock
import Testing
import Bag
import Money
import Product
@testable import BagUITestSupport
@testable import BagUI

@MainActor
@Suite("Hiding what changed", .serialized)
struct HidingWhatChangedTests {
    private let settings: StubObserveSettingUseCase
    private let shop: FakeShop
    private let viewModel: BagScreenViewModel

    init() {
        let settings = StubObserveSettingUseCase(turnedOff: [.bagChangesSection])
        let shop = FakeShop(
            bag: Bag(items: [bagItem(1, price: 9.99), bagItem(2, price: 5)]),
            catalog: [.fixture(id: 1, price: 12.99), .fixture(id: 2, availability: .outOfStock)]
        )
        self.settings = settings
        self.shop = shop
        let user = User(shop: shop, settings: settings)
        self.viewModel = user.bagScreen
    }

    @Test("The user who switched the changes section off sees nothing listed, and lines that are still the truth")
    func switchedOff() async {
        await viewModel.onAppear()

        #expect(viewModel.hasChanges == false)
        #expect(viewModel.changes.isEmpty)
        #expect(viewModel.rows.map(\.id) == [pid(1)])
        #expect(viewModel.total == usd(12.99))
    }

    @Test("The user who switches the changes section back on sees what changed, without leaving the bag")
    func switchedBackOn() async {
        await viewModel.onAppear()

        settings.turn(.bagChangesSection, on: true)
        await until { viewModel.hasChanges }

        #expect(Set(viewModel.changes.map(\.id)) == [
            .priceWentUp(productId: pid(1), from: usd(9.99), to: usd(12.99)),
            .soldOut(productId: pid(2))
        ])
    }

    @Test("The user who switches the changes section off no longer sees a list that was showing")
    func switchedOffWhileShowing() async {
        settings.turn(.bagChangesSection, on: true)
        await viewModel.onAppear()
        #expect(viewModel.hasChanges)

        settings.turn(.bagChangesSection, on: false)
        await until { !viewModel.hasChanges }

        #expect(viewModel.hasChanges == false)
    }

    @Test("The user who leaves with the changes section hidden has still seen them")
    func leavingStillKeepsTheBagAsSeen() async {
        await viewModel.onAppear()

        viewModel.didDisappear()
        settings.turn(.bagChangesSection, on: true)
        await viewModel.onAppear()

        #expect(shop.currentBag.items.map(\.id) == [pid(1)])
        #expect(shop.currentBag.total == usd(12.99))
        #expect(viewModel.hasChanges == false)
    }

    @Test("The user who has another setting off still sees the changes section")
    func anotherSettingDoesNotHideIt() async {
        settings.turn(.bagChangesSection, on: true)
        settings.turn(.favoritesStockAlertsSection, on: false)

        await viewModel.onAppear()

        #expect(viewModel.hasChanges)
    }
}
