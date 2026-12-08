import Foundation
import Testing
import Product
import Session
import Wishlist
import WishlistData

@Suite("A wishlist as it is kept on the device")
struct StoredWishlistTests {
    private let kept = Data(#"[{"id":7,"dateAdded":773020800},{"id":3,"dateAdded":773020860}]"#.utf8)

    private let saved = [
        WishlistItem(productId: ProductID(rawValue: 7), dateAdded: Date(timeIntervalSinceReferenceDate: 773_020_800)),
        WishlistItem(productId: ProductID(rawValue: 3), dateAdded: Date(timeIntervalSinceReferenceDate: 773_020_860))
    ]

    @Test("What was saved under the old key is read in the old shape")
    func readsWhatWasKept() throws {
        #expect(try StoredWishlist(data: kept).items == saved)
    }

    @Test("A wishlist is filed under its owner's id, where it always was")
    func isFiledUnderItsOwner() {
        #expect(WishlistKey(for: UserID(rawValue: 42)).name == "wishlist.42")
    }

    @Test("Somebody else's wishlist is filed somewhere else")
    func belongsToItsOwner() {
        #expect(WishlistKey(for: UserID(rawValue: 1)).name != WishlistKey(for: UserID(rawValue: 42)).name)
    }

    @Test("What is written is the same JSON the old place held")
    func writesTheSameShape() throws {
        let written = try StoredWishlist(items: saved).data()

        let object = try #require(try JSONSerialization.jsonObject(with: written) as? [[String: Double]])
        #expect(object == [["id": 7, "dateAdded": 773_020_800], ["id": 3, "dateAdded": 773_020_860]])
    }
}
