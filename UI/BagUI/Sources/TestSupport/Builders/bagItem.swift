import MoneyTestSupport
import Foundation
import Bag
import Money
import Product
import ProductTestSupport

func oneJustAdded(_ id: Int, price: Decimal) -> BagItem {
    bagItem(id, quantity: 1, price: price, addedAt: Date())
}

func bagItem(_ id: Int, quantity: Int, price: Decimal, addedAt: Date) -> BagItem {
    BagItem(productId: pid(id), quantity: quantity, lastKnownPrice: usd(price), dateAdded: addedAt)
}
