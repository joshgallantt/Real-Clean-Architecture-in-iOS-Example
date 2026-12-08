import Foundation
import Testing
import Product
@testable import Wishlist

@Suite("Wishlist")
struct WishlistTests {
    private func item(_ id: Int, at date: Date) -> WishlistItem {
        WishlistItem(productId: ProductID(rawValue: id), dateAdded: date)
    }

    @Test("A new wishlist is empty")
    func empty() {
        #expect(Wishlist(items: []).isEmpty)
        #expect(Wishlist(items: []).itemCount == 0)
    }

    @Test("Saving something puts it on the list")
    func adding() {
        let list = Wishlist(items: []).adding(item(1, at: Date()))

        #expect(list.contains(productId: ProductID(rawValue: 1)))
        #expect(list.itemCount == 1)
    }

    @Test("A list does not contain what was never saved")
    func doesNotContain() {
        #expect(Wishlist(items: []).contains(productId: ProductID(rawValue: 1)) == false)
    }

    @Test("Saving the same thing twice saves it once")
    func addingTwice() {
        let list = Wishlist(items: []).adding(item(1, at: Date())).adding(item(1, at: Date()))

        #expect(list.itemCount == 1)
    }

    @Test("The newest save comes first")
    func newestFirst() {
        let list = Wishlist(items: [
            item(1, at: .distantPast),
            item(2, at: .now)
        ])

        #expect(list.items.map(\.productId) == [ProductID(rawValue: 2), ProductID(rawValue: 1)])
    }

    @Test("Building one from duplicates keeps one of each")
    func initialiserDeduplicates() {
        let list = Wishlist(items: [item(1, at: Date()), item(1, at: Date()), item(2, at: Date())])

        #expect(list.itemCount == 2)
    }

    @Test("Removing takes it off")
    func removing() {
        let list = Wishlist(items: []).adding(item(1, at: Date())).removing(productId: ProductID(rawValue: 1))

        #expect(list.isEmpty)
    }

    @Test("Removing leaves everything else alone")
    func removingOne() {
        let list = Wishlist(items: [])
            .adding(item(1, at: Date()))
            .adding(item(2, at: Date()))
            .removing(productId: ProductID(rawValue: 1))

        #expect(list.items.map(\.productId) == [ProductID(rawValue: 2)])
    }

    @Test("Removing something that was never saved changes nothing")
    func removingWhatIsNotThere() {
        let list = Wishlist(items: []).adding(item(1, at: Date()))

        #expect(list.removing(productId: ProductID(rawValue: 9)) == list)
    }

    @Test("Saving never changes the list it was asked of")
    func sideEffectFree() {
        let before = Wishlist(items: []).adding(item(1, at: Date()))
        _ = before.adding(item(2, at: Date()))

        #expect(before.itemCount == 1)
    }

    @Test("A saved item is identified by its product")
    func itemIdentity() {
        #expect(item(3, at: Date()).id == ProductID(rawValue: 3))
    }

    @Test("Two lists holding the same things are the same")
    func equality() {
        let when = Date()
        #expect(Wishlist(items: [item(1, at: when)]) == Wishlist(items: [item(1, at: when)]))
        #expect(Wishlist(items: [item(1, at: when)]) != Wishlist(items: [item(2, at: when)]))
    }
}
