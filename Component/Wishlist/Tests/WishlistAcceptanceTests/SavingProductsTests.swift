import Foundation
import ProductTestSupport
import Testing
import Product
import Wishlist

@MainActor
@Suite("Saving products for later")
struct SavingProductsTests {
    @Test("The user who is signed in saves two things and finds both waiting, most recent first")
    func savesTwoThings() async {
        let user = User(signedInAs: 42)

        await user.save(productId: 1)
        await user.save(productId: 2)

        #expect(user.wishlist.items.map(\.id) == [pid(2), pid(1)])
    }

    @Test("The user who taps the heart twice on the same product saves it once")
    func savingTwice() async {
        let user = User(signedInAs: 42)

        await user.save(productId: 1)
        await user.save(productId: 1)

        #expect(user.wishlist.itemCount == 1)
    }

    @Test("The user who saves something already saved does not shuffle it back to the top")
    func savingAgainDoesNotReorder() async {
        let user = User(signedInAs: 42)
        await user.save(productId: 1)
        await user.save(productId: 2)

        await user.save(productId: 1)

        #expect(user.wishlist.items.map(\.id) == [pid(2), pid(1)])
    }

    @Test("The user who unsaves a product takes it out and leaves the rest")
    func unsaving() async {
        let user = User(signedInAs: 42)
        await user.save(productId: 1)
        await user.save(productId: 2)

        await user.unsave(productId: 1)

        #expect(user.wishlist.items.map(\.id) == [pid(2)])
    }

    @Test("The user who unsaves something that was never saved changes nothing")
    func unsavingSomethingNeverSaved() async {
        let user = User(signedInAs: 42)
        await user.save(productId: 1)

        await user.unsave(productId: 99)

        #expect(user.wishlist.items.map(\.id) == [pid(1)])
    }

    @Test("The user sees the heart on a product fill and empty as that product is saved and unsaved")
    func theHeartFollowsOneProduct() async {
        let user = User(signedInAs: 42)
        await user.watchTheHeart(onProductId: 7)

        #expect(user.heartIsFilled[pid(7)] == false)

        await user.save(productId: 7)
        #expect(user.heartIsFilled[pid(7)] == true)

        await user.unsave(productId: 7)
        #expect(user.heartIsFilled[pid(7)] == false)
    }

    @Test("The user sees the heart on a product ignore the rest of the list moving around it")
    func theHeartIgnoresEverythingElse() async {
        let user = User(signedInAs: 42)
        await user.watchTheHeart(onProductId: 7)
        await user.save(productId: 7)

        await user.save(productId: 99)
        await user.unsave(productId: 99)

        #expect(user.heartIsFilled[pid(7)] == true)
    }
}
