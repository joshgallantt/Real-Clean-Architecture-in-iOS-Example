import Tracking
import Foundation
import ProductTestSupport
import Testing
import Product
@testable import StockAlertUI
import SnackbarUI
import SnackbarUITestSupport

@MainActor
@Suite("Seeing what is back, and what is not yet", .serialized)
struct SeeingWhatIsBackTests {
    private let tab = TrackingContext.screen("wishlist")

    @Test("The user sees what is still sold out, as sold out")
    func stillSoldOutIsShown() async throws {
        let user = User()
        user.shop.sells(1)
        user.shop.soldOut = [pid(1)]
        await user.list.onAppear(in: tab)

        try await user.asksAbout(1)
        await user.settle()

        #expect(user.list.products.map(\.id) == [pid(1)])
        #expect(user.list.products.map(\.availability.isAvailable) == [false])
    }

    @Test("The user sees what the shop has again first, ready to buy, from the very same alerts")
    func whatIsBackComesFirst() async throws {
        let user = User()
        user.shop.sells(1, 2)
        user.shop.soldOut = [pid(1)]
        await user.list.onAppear(in: tab)

        try await user.asksAbout(1, 2)
        await user.settle()

        #expect(user.list.products.map(\.id) == [pid(2), pid(1)])
        #expect(user.list.products.map(\.availability.isAvailable) == [true, false])
    }

    @Test("The user is not shown an alert for something the shop no longer sells")
    func discontinued() async throws {
        let user = User()
        user.shop.sells(1)
        await user.list.onAppear(in: tab)

        try await user.asksAbout(1, 2)
        await user.settle()

        #expect(user.list.products.map(\.id) == [pid(1)])
    }

    @Test("The user whose shop cannot be reached finds their alerts as they were, and is told so")
    func cannotBeReached() async throws {
        let user = User()
        user.shop.sells(1)
        await user.list.onAppear(in: tab)
        try await user.asksAbout(1)
        await user.settle()

        user.shop.cannotBeReached = true
        try await user.asksAbout(1, 2)
        await user.settle()

        #expect(user.list.products.map(\.id) == [pid(1)])
        #expect(user.snackbars.shown.first?.title == "Stock Alerts Won't Load")
    }

    @Test("The user who clears the list turns off every alert on it, back or not")
    func clearingTakesEverything() async throws {
        let user = User()
        user.shop.sells(1, 2)
        user.shop.soldOut = [pid(1)]
        await user.list.onAppear(in: tab)
        try await user.asksAbout(1, 2)
        await user.settle()

        user.list.didConfirmClear(in: tab)
        await user.settle()

        #expect(user.cleared == [pid(2), pid(1)])
    }

    @Test("The user who clears an empty list of alerts asks nothing of anybody")
    func clearingNothing() async {
        let user = User()
        await user.list.onAppear(in: tab)
        await user.settle()

        user.list.didConfirmClear(in: tab)
        await user.settle()

        #expect(user.cleared.isEmpty)
    }
}
