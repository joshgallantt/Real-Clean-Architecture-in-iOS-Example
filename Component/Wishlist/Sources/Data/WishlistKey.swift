public import Session

public struct WishlistKey: Sendable {
    public let name: String

    public init(for owner: UserID) {
        name = "wishlist.\(owner.rawValue)"
    }
}
