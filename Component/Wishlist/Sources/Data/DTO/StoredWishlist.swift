public import Foundation
public import Wishlist

public struct StoredWishlist: Sendable {
    public let items: [WishlistItem]

    public init(items: [WishlistItem]) {
        self.items = items
    }

    public init(data: Data) throws {
        items = try JSONDecoder().decode([WishlistItemDTO].self, from: data).map { $0.toDomain() }
    }

    public func data() throws -> Data {
        try JSONEncoder().encode(items.map(WishlistItemDTO.init(from:)))
    }
}
