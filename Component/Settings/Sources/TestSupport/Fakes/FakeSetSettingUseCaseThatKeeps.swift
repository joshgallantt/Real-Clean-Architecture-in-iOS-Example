public import Broadcast
public import Settings

@MainActor
public final class FakeSetSettingUseCaseThatKeeps: SetSettingUseCase {
    private let shopper: MainBroadcast<FakeShopperSettings>

    public init(shopper: MainBroadcast<FakeShopperSettings>) {
        self.shopper = shopper
    }

    public func callAsFunction(_ key: SettingKey, isOn: Bool) async -> Result<Void, SettingsError> {
        let present = shopper.value
        shopper.send(
            FakeShopperSettings(settings: present.settings.setting(key, to: isOn), signedIn: present.signedIn)
        )
        return .success(())
    }
}
