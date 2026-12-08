public import Session

public struct OrdersKey: Sendable {
    public let name: String

    public init(for owner: UserID) {
        name = "orders.\(owner.rawValue)"
    }
}
