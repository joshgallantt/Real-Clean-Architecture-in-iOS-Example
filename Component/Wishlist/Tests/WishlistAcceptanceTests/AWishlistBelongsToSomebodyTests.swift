import Foundation
import ProductTestSupport
import Testing
import Product
import Wishlist

@MainActor
@Suite("A wishlist belongs to somebody")
struct AWishlistBelongsToSomebodyTests {
    @Test("The user who is a guest is asked to sign in rather than quietly saving nothing")
    func guestIsAskedToSignIn() async {
        let user = User()

        let outcome = await user.save(productId: 1)

        #expect(outcome.failure == .unauthenticated)
        #expect(user.wishlist.isEmpty)
    }

    @Test("The user who is a guest cannot unsave either — there is no list of theirs to change")
    func guestCannotUnsave() async {
        let user = User()

        #expect(await user.unsave(productId: 1).failure == .unauthenticated)
    }

    @Test("The user who signs in after being asked can save what they were after")
    func signingInThenSaving() async {
        let user = User()
        #expect(await user.save(productId: 1).failure == .unauthenticated)

        await user.signIn(asUserId: 42)

        #expect(await user.save(productId: 1).failure == nil)
        #expect(user.wishlist.items.map(\.id) == [pid(1)])
    }

    @Test("The user still has their saved products when they come back")
    func listSurvivesLeaving() async {
        let user = User(signedInAs: 42)
        await user.save(productId: 1)
        await user.save(productId: 2)

        let returning = await user.leaveAndComeBack()

        #expect(returning.wishlist.items.map(\.id) == [pid(2), pid(1)])
    }

    @Test("The user does not see another user's saved products")
    func listsAreNotShared() async {
        let user = User(signedInAs: 1)
        await user.save(productId: 7)

        await user.signIn(asUserId: 2)

        #expect(user.wishlist.isEmpty)

        await user.signIn(asUserId: 1)
        #expect(user.wishlist.items.map(\.id) == [pid(7)])
    }

    @Test("The user who signs out while a save is still being written leaves nothing on screen for whoever is next")
    func signingOutWhileASaveIsBeingWritten() async {
        let user = User(signedInAs: 42)
        let saving = await user.startsSavingWhileTheDiskIsSlow(productId: 1)

        await user.signOut()
        await user.theDiskFinishes(saving)

        #expect(user.wishlist.isEmpty)
    }

    @Test("The user who signs out leaves nothing of their saved list on screen")
    func signingOutClearsTheList() async {
        let user = User(signedInAs: 42)
        await user.save(productId: 1)

        await user.signOut()

        #expect(user.wishlist.isEmpty)
    }
}
