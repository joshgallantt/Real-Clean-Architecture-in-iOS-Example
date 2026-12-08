import Foundation
import Testing
import Product
import Session
import Wishlist
import WishlistData

@Suite("A wishlist kept before wishlists were files")
struct WishlistKeptBeforeFilesTests {
    private let directory = FileManager.default.temporaryDirectory
        .appending(path: UUID().uuidString, directoryHint: .isDirectory)

    private let keptByAnEarlierVersion = StubLegacyWishlistStore(kept: [
        "wishlist.42": Data(#"[{"id":7,"dateAdded":773020800},{"id":3,"dateAdded":773020860}]"#.utf8)
    ])

    private let saved = [
        WishlistItem(productId: ProductID(rawValue: 7), dateAdded: Date(timeIntervalSinceReferenceDate: 773_020_800)),
        WishlistItem(productId: ProductID(rawValue: 3), dateAdded: Date(timeIntervalSinceReferenceDate: 773_020_860))
    ]

    @Test("What was saved under the old key is read in the old shape")
    func readsWhatWasKept() {
        let store = FileWishlistStore(directory: directory, legacy: keptByAnEarlierVersion)

        #expect(store.getItems(for: UserID(rawValue: 42)) == saved)
    }

    @Test("Once read, it is kept as a file and no longer needs the old place")
    func keepsItAsAFile() {
        _ = FileWishlistStore(directory: directory, legacy: keptByAnEarlierVersion).getItems(for: UserID(rawValue: 42))

        let later = FileWishlistStore(directory: directory, legacy: StubLegacyWishlistStore(kept: [:]))

        #expect(later.getItems(for: UserID(rawValue: 42)) == saved)
    }

    @Test("Somebody else's old wishlist is not handed over")
    func belongsToItsOwner() {
        let store = FileWishlistStore(directory: directory, legacy: keptByAnEarlierVersion)

        #expect(store.getItems(for: UserID(rawValue: 1)).isEmpty)
    }

    @Test("A file is the same JSON the old place held")
    func writesTheSameShape() async throws {
        let store = FileWishlistStore(directory: directory, legacy: StubLegacyWishlistStore(kept: [:]))

        try await store.setItems(saved, for: UserID(rawValue: 42))

        let written = try Data(contentsOf: directory.appending(path: "42.json"))
        let object = try #require(try JSONSerialization.jsonObject(with: written) as? [[String: Double]])
        #expect(object == [["id": 7, "dateAdded": 773_020_800], ["id": 3, "dateAdded": 773_020_860]])
    }
}
