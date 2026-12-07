import Broadcast
import Foundation
import Settings
import TestClock
import Tracking
import TrackingTestSupport
import SettingsTestSupport
@testable import SettingsUI

@MainActor
final class Shopper {
    private let shop: MainBroadcast<FakeShopperSettings>
    private let setSetting: FakeSetSettingUseCaseThatKeeps

    private lazy var screen = SettingsScreenViewModel(
        observeOfferedSettings: FakeObserveOfferedSettingsUseCaseForShopper(shopper: shop),
        setSetting: setSetting,
        trackScreenView: SpyTrackScreenViewUseCase(),
        trackElementInteraction: SpyTrackElementInteractionUseCase()
    )

    init(signedIn: Bool = false, settings: Settings = Settings()) {
        shop = MainBroadcast(FakeShopperSettings(settings: settings, signedIn: signedIn))
        setSetting = FakeSetSettingUseCaseThatKeeps(shopper: shop)
    }

    func opensScreen() async {
        screen.onAppear()
        await seesWhatIsOffered()
    }

    func toggles(_ key: SettingKey, to isOn: Bool) {
        screen.didToggle(key, to: isOn, in: .screen("settings"))
    }

    func signIn(settings: Settings = Settings()) async {
        shop.send(FakeShopperSettings(settings: settings, signedIn: true))
        await seesWhatIsOffered()
    }

    func signOut(settings: Settings = Settings()) async {
        shop.send(FakeShopperSettings(settings: settings, signedIn: false))
        await seesWhatIsOffered()
    }

    var sectionsShown: [String] { screen.sections.map(\.title) }

    func rowsShown(in section: String) -> [String] {
        screen.sections.first { $0.title == section }?.rows.map(\.title) ?? []
    }

    func isOn(_ key: SettingKey) -> Bool? {
        screen.sections.flatMap(\.rows).first { $0.id == key }?.isOn
    }

    func settle() async {
        await screen.inFlight?.value
        await seesWhatIsOffered()
    }

    private func seesWhatIsOffered() async {
        await until { self.shown == self.offered }
    }

    private var shown: [SettingKey: Bool] {
        Dictionary(uniqueKeysWithValues: screen.sections.flatMap(\.rows).map { ($0.id, $0.isOn) })
    }

    private var offered: [SettingKey: Bool] {
        let present = shop.value
        return Dictionary(
            uniqueKeysWithValues: Setting.offered(from: present.settings, signedIn: present.signedIn).map { ($0.key, $0.isOn) }
        )
    }
}
