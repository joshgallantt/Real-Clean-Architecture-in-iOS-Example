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
struct KeepingAnEyeOnThingsTests {
    @Test("The user sees what they have kept, filled in from the shop")
    func showsWhatIsKept() async {
        let user = User()
        user.shop.sells(1, 2)
        user.list.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))

        user.keeps(1, 2)
        await user.settle()

        #expect(user.list.products.map(\.id) == [pid(1), pid(2)])
        #expect(user.list.savedCount == 2)
    }

    @Test("The user who keeps nothing sees nothing, and the shop is asked nothing")
    func nothingKept() async {
        let user = User()
        user.shop.sells(1)
        user.list.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))

        await user.settle()

        #expect(user.list.isEmpty)

        user.keeps(1)
        await user.settle()

        #expect(user.shop.asked == [[pid(1)]])
    }

    @Test("The user is not shown a kept thing the shop no longer answers about")
    func discontinued() async {
        let user = User()
        user.shop.sells(1)
        user.list.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))

        user.keeps(1, 2)
        await user.settle()

        #expect(user.list.products.map(\.id) == [pid(1)])
    }

    @Test("The user whose shop cannot be reached finds their kept list as it was")
    func cannotBeReached() async {
        let user = User()
        user.shop.cannotBeReached = true
        user.list.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))

        user.keeps(1, 2)
        await user.settle()

        #expect(user.list.isEmpty)
        #expect(user.snackbars.shown.first?.title == "Faves Won't Load")
    }

    @Test("The user is told how many they have kept, not how many are on screen")
    func countIsOfEverythingKept() async {
        let user = User()
        user.pageSize = 2
        user.shop.stillSells = Set((1...5).map(pid))
        user.list.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))

        user.keeps(idsUpTo: 5)
        await user.settle()

        #expect(user.list.products.count == 2)
        #expect(user.list.savedCount == 5)
    }

    @Test("The user who reaches the end of their kept list gets the next page")
    func paging() async {
        let user = User()
        user.pageSize = 2
        user.shop.stillSells = Set((1...5).map(pid))
        user.list.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))
        user.keeps(idsUpTo: 5)
        await user.settle()

        user.list.didLayOut(user.list.products[user.list.products.count - 1], in: TrackingContext.screen(WishlistTrackingPlan.screen))
        await user.settle()

        #expect(user.list.products.count == 4)
    }

    @Test("The user who keeps one more thing does not have the shop asked again about the rest")
    func doesNotReaskForWhatItHas() async {
        let user = User()
        user.shop.sells(1, 2)
        user.list.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))
        user.keeps(1)
        await user.settle()

        user.keeps(1, 2)
        await user.settle()

        #expect(user.shop.asked == [[pid(1)], [pid(2)]])
    }

    @Test("The user who stops keeping something sees it go, and the shop is not asked again")
    func stopsKeeping() async {
        let user = User()
        user.shop.sells(1, 2)
        user.list.onAppear(in: TrackingContext.screen(WishlistTrackingPlan.screen))
        user.keeps(1, 2)
        await user.settle()

        user.stopsKeeping(1)
        await user.settle()

        #expect(user.list.products.map(\.id) == [pid(2)])
        #expect(user.shop.asked == [[pid(1), pid(2)]])
    }
}
