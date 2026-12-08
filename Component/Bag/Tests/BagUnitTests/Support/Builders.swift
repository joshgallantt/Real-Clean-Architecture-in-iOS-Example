import MoneyTestSupport
import Foundation
import Money
import Product
import ProductTestSupport
@testable import Bag

func item(_ id: Int, quantity: Int, at price: Decimal, added: Date) -> BagItem {
    BagItem(productId: pid(id), quantity: quantity, lastKnownPrice: usd(price), dateAdded: added)
}

func oneJustAdded(_ id: Int, at price: Decimal) -> BagItem {
    item(id, quantity: 1, at: price, added: Date())
}
