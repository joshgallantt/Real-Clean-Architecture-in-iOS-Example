import Tracking
import Foundation
import ProductTestSupport
import Testing
import Product
@testable import WishlistUI
import SnackbarUI
import SnackbarUITestSupport

@MainActor
@Suite("Keeping an eye on things", .serialized)
/// Evans, *Domain-Driven Design* (2003), Ch. 2 — Ubiquitous Language: what a shopper sees on the
/// tab they keep things on, of the things they saved because they liked them.
struct KeepingAnEyeOnThingsTests {
    @Test("What a shopper has kept is filled in from the shop")
    func showsWhatIsKept() async {
        let keeper = AKeeper()
        keeper.shop.sells(1, 2)
        keeper.list.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))

        keeper.keeps(1, 2)
        await keeper.settle()

        #expect(keeper.list.products.map(\.id) == [pid(1), pid(2)])
        #expect(keeper.list.savedCount == 2)
    }

    @Test("Keeping nothing shows nothing, and asks the shop nothing")
    func nothingKept() async {
        let keeper = AKeeper()
        keeper.list.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))

        await keeper.settle()

        #expect(keeper.list.isEmpty)
        #expect(keeper.shop.asked.isEmpty)
    }

    @Test("Something the shop no longer answers about is not shown")
    func discontinued() async {
        let keeper = AKeeper()
        keeper.shop.sells(1)
        keeper.list.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))

        keeper.keeps(1, 2)
        await keeper.settle()

        #expect(keeper.list.products.map(\.id) == [pid(1)])
    }

    /// The one that matters most: a dropped connection must never empty a shopper's list.
    @Test("A shop that cannot be reached leaves the list as it was")
    func cannotBeReached() async {
        let keeper = AKeeper()
        keeper.shop.cannotBeReached = true
        keeper.list.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))

        keeper.keeps(1, 2)
        await keeper.settle()

        #expect(keeper.list.isEmpty)
        #expect(keeper.snackbars.shown.first?.title == "Faves Won't Load")
    }

    @Test("The count is what the shopper has kept, not what is on screen")
    func countIsOfEverythingKept() async {
        let keeper = AKeeper()
        keeper.pageSize = 2
        keeper.shop.stillSells = Set((1...5).map(pid))
        keeper.list.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))

        keeper.keeps(idsUpTo: 5)
        await keeper.settle()

        #expect(keeper.list.products.count == 2)
        #expect(keeper.list.savedCount == 5)
    }

    @Test("Reaching the end of the list asks for the next page")
    func paging() async {
        let keeper = AKeeper()
        keeper.pageSize = 2
        keeper.shop.stillSells = Set((1...5).map(pid))
        keeper.list.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))
        keeper.keeps(idsUpTo: 5)
        await keeper.settle()

        keeper.list.didLayOut(keeper.list.products[keeper.list.products.count - 1], in: TrackingContext.screen(WishlistTrackingPlan.screen))
        await keeper.settle()

        #expect(keeper.list.products.count == 4)
    }

    @Test("Something already filled in is not asked about again")
    func doesNotReaskForWhatItHas() async {
        let keeper = AKeeper()
        keeper.shop.sells(1, 2)
        keeper.list.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))
        keeper.keeps(1)
        await keeper.settle()

        keeper.keeps(1, 2)
        await keeper.settle()

        #expect(keeper.shop.asked == [[pid(1)], [pid(2)]])
    }

    @Test("Something the shopper stops keeping goes, and is not asked about again")
    func stopsKeeping() async {
        let keeper = AKeeper()
        keeper.shop.sells(1, 2)
        keeper.list.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))
        keeper.keeps(1, 2)
        await keeper.settle()

        keeper.stopsKeeping(1)
        await keeper.settle()

        #expect(keeper.list.products.map(\.id) == [pid(2)])
        #expect(keeper.shop.asked == [[pid(1), pid(2)]])
    }
}
