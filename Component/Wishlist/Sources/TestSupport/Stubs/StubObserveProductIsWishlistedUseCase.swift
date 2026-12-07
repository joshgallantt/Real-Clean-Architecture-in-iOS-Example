import Broadcast
public import Product
public import Wishlist

@MainActor
public final class StubObserveProductIsWishlistedUseCase: ObserveProductIsWishlistedUseCase {
    private let broadcast: MainBroadcast<Bool>

    public init(_ isWishlisted: Bool = false) {
        broadcast = MainBroadcast(isWishlisted)
    }

    public var isWishlisted: Bool { broadcast.value }

    public func send(_ isWishlisted: Bool) { broadcast.send(isWishlisted) }

    public func callAsFunction(productId: ProductID) -> AsyncStream<Bool> { broadcast.values() }
}
