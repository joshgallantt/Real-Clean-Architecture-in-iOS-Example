import Broadcast
public import Wishlist

@MainActor
public final class StubObserveWishlistUseCase: ObserveWishlistUseCase {
    private let wishlists = MainBroadcast(Wishlist(items: []))

    public init() {}

    public var wishlist: Wishlist { wishlists.value }

    public func send(_ wishlist: Wishlist) { wishlists.send(wishlist) }

    public func callAsFunction() -> AsyncStream<Wishlist> { wishlists.values() }
}
