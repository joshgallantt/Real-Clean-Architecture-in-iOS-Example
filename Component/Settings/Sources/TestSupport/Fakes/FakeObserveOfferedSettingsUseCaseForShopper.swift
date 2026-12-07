public import Broadcast
public import Settings

@MainActor
public struct FakeObserveOfferedSettingsUseCaseForShopper: ObserveOfferedSettingsUseCase {
    private let shopper: MainBroadcast<FakeShopperSettings>

    public init(shopper: MainBroadcast<FakeShopperSettings>) {
        self.shopper = shopper
    }

    public func callAsFunction() -> AsyncStream<[Setting]> {
        shopper.values().mapped { Setting.offered(from: $0.settings, signedIn: $0.signedIn) }
    }
}
