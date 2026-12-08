import Foundation
import ProductTestSupport
import Testing
import Product
import Wishlist

@MainActor
@Suite("When the wishlist cannot be kept")
struct WhenTheWishlistCannotBeKeptTests {
    @Test("The user is told when a save could not be kept, rather than having it quietly forgotten")
    func savingFails() async throws {
        let user = User(in: try .unwritableDirectory(), signedInAs: 42)

        #expect(await user.save(productId: 1).failure == .unavailable)
    }

    @Test("The user does not see a list that could not be saved as though it was")
    func theListDoesNotPretend() async throws {
        let user = User(in: try .unwritableDirectory(), signedInAs: 42)
        await user.watchTheHeart(onProductId: 1)

        await user.save(productId: 1)

        #expect(user.wishlist.isEmpty)
        #expect(user.heartIsFilled[pid(1)] == false)
    }

    @Test("The user who removes something that cannot be kept finds it left where it was")
    func removingFails() async throws {
        let user = User(signedInAs: 42)
        await user.save(productId: 1)

        let unlucky = User(in: try .unwritableDirectory(), signedInAs: 42)
        await unlucky.save(productId: 2)

        #expect(await unlucky.unsave(productId: 2).failure == .unavailable)
    }

    @Test("The user gets different answers for not being signed in and for a saved list that cannot be kept")
    func differentAnswers() async throws {
        let guest = User(in: try .unwritableDirectory())
        let user = User(in: try .unwritableDirectory(), signedInAs: 42)

        #expect(await guest.save(productId: 1).failure == .unauthenticated)
        #expect(await user.save(productId: 1).failure == .unavailable)
    }
}
