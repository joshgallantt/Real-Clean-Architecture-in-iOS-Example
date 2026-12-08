public import Broadcast
public import Settings

@MainActor
public struct FakeObserveOfferedSettingsUseCaseForShopper: ObserveOfferedSettingsUseCase {
    private let shopper: MainBroadcast<FakeShopperSettings>

    public init(shopper: MainBroadcast<FakeShopperSettings>) {
        self.shopper = shopper
    }

    public func callAsFunction() -> AsyncStream<[Setting]> {
        let shoppers = shopper.values()
        let (offered, offer) = AsyncStream.makeStream(of: [Setting].self)
        let offering = Task { @MainActor in
            for await shopper in shoppers {
                offer.yield(Setting.offered(from: shopper.settings, signedIn: shopper.signedIn))
            }
            offer.finish()
        }
        offer.onTermination = { _ in offering.cancel() }
        return offered
    }
}
