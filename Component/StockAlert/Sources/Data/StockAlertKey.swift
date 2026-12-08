public import Session

public struct StockAlertKey: Sendable {
    public let name: String

    public init(for owner: UserID) {
        name = "stockAlerts.\(owner.rawValue)"
    }
}
