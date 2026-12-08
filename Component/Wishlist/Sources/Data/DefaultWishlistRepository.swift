import Broadcast
public import Product
public import Session
public import Wishlist

@MainActor
public final class DefaultWishlistRepository: WishlistRepository {
    private let store: WishlistStore
    private let currentOwner: @MainActor () -> UserID?
    private let wishlists: MainBroadcast<Wishlist>
    private var owner: UserID?

    public init(
        store: WishlistStore,
        owner: @escaping @MainActor () -> UserID?,
        ownerValues: AsyncStream<UserID?>
    ) {
        let present = owner()
        self.store = store
        self.currentOwner = owner
        self.owner = present
        self.wishlists = MainBroadcast(Wishlist(items: store.getItems(for: present)))

        Task { [weak self] in
            for await _ in ownerValues {
                self?.followOwner()
            }
        }
    }

    public var wishlist: Wishlist {
        followOwner()
        return wishlists.value
    }

    public func wishlistValues() -> AsyncStream<Wishlist> {
        followOwner()
        return wishlists.values()
    }

    public func isWishlistedValues(productId: ProductID) -> AsyncStream<Bool> {
        followOwner()
        return wishlists.values { $0.contains(productId: productId) }
    }

    public func save(_ wishlist: Wishlist) async throws {
        followOwner()
        let writtenFor = owner
        try await store.setItems(wishlist.items, for: writtenFor)
        followOwner()
        guard owner == writtenFor else { return }
        wishlists.send(wishlist)
    }

    private func followOwner() {
        let present = currentOwner()
        guard present != owner else { return }
        owner = present
        wishlists.send(Wishlist(items: store.getItems(for: present)))
    }
}
