import Foundation
import Testing
import Product
@testable import HomeUITestSupport
import Home

@MainActor
@Suite("Loading and trouble", .serialized)
struct LoadingAndTroubleTests {
    @Test("The user whose Home could not be drawn is told, not shown an empty Home")
    func homeCouldNotBeDrawn() async {
        let user = User()
        user.theShopCannotDrawAFeed()

        await user.opensHome()

        #expect(user.carouselsShown.isEmpty)
        #expect(user.isOfferedAnotherGo)
    }

    @Test("The user who tries again re-runs the draw, and is shown what succeeds this time")
    func retryShowsWhatSucceeds() async {
        let user = User()
        user.theShopCannotDrawAFeed()
        await user.opensHome()
        user.sells(.beauty, products(1...5, category: "beauty"))

        await user.triesAgain()

        #expect(user.carouselsShown.map(\.category.name) == ["Beauty"])
        #expect(!user.isOfferedAnotherGo)
        #expect(user.drawAttempts == 2)
    }

    @Test("The user who sees Home appear again once it has loaded does not cause a fresh draw")
    func doesNotAskAgainOnceLoaded() async {
        let user = User()
        user.sells(.beauty, products(1...5, category: "beauty"))
        await user.opensHome()
        let firstVisit = user.carouselsShown

        await user.opensHome()

        #expect(user.carouselsShown == firstVisit)
        #expect(user.drawAttempts == 1)
    }
}
