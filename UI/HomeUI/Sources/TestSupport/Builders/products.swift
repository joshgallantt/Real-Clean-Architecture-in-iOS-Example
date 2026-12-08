import Foundation
import Product
import ProductTestSupport

func products(
    _ ids: ClosedRange<Int>,
    category: String,
    availability: Availability
) -> [Product] {
    ids.map { Product.fixture(id: $0, price: 9.99, category: category, availability: availability) }
}
