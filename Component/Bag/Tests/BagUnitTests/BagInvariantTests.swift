import Foundation
import ProductTestSupport
import Testing
import Money
import Product
@testable import Bag

@Suite("Bag invariants")
struct BagInvariantTests {
    @Test("A new bag is empty and worth nothing")
    func empty() {
        #expect(Bag(items: []).isEmpty)
        #expect(Bag(items: []).itemCount == 0)
        #expect(Bag(items: []).total == nil)
    }

    @Test("A line with none of it is not a line")
    func dropsZeroQuantity() {
        #expect(Bag(items: [item(1, quantity: 0, at: 5, added: Date())]).isEmpty)
    }

    @Test("Nor is a line with less than none")
    func dropsNegativeQuantity() {
        #expect(Bag(items: [item(1, quantity: -2, at: 5, added: Date())]).isEmpty)
    }

    @Test("One line per product — two of the same merge into one")
    func mergesDuplicates() {
        let bag = Bag(items: [item(1, quantity: 2, at: 5, added: Date()), item(1, quantity: 3, at: 5, added: Date())])

        #expect(bag.items.count == 1)
        #expect(bag.quantity(of: pid(1)) == 5)
    }

    @Test("The newest thing chosen comes first")
    func newestFirst() {
        let bag = Bag(items: [
            item(1, quantity: 1, at: 5, added: .distantPast),
            item(2, quantity: 1, at: 5, added: .now)
        ])

        #expect(bag.items.map(\.productId) == [pid(2), pid(1)])
    }

    @Test("A bag holds what it holds")
    func holds() {
        let bag = Bag(items: [oneJustAdded(1, at: 5)])

        #expect(bag.holds(productId: pid(1)))
        #expect(bag.holds(productId: pid(2)) == false)
    }

    @Test("Asking how many of something it does not hold is none")
    func quantityOfNothing() {
        #expect(Bag(items: []).quantity(of: pid(1)) == 0)
    }
}
