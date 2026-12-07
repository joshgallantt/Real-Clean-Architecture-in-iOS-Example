public import Settings

public struct FakeShopperSettings: Equatable, Sendable {
    public var settings: Settings
    public var signedIn: Bool

    public init(settings: Settings, signedIn: Bool) {
        self.settings = settings
        self.signedIn = signedIn
    }
}
