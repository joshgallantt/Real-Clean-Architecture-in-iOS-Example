import Foundation
import SettingsTestSupport
import TestClock
import Testing
import Settings
import Tracking
import TrackingTestSupport
@testable import SettingsUI

@MainActor
@Suite("Settings screen")
struct SettingsScreenViewModelTests {
    private func makeViewModel(
        observeOfferedSettings: SpyObserveOfferedSettingsUseCase,
        setSetting: SpySetSettingUseCase
    ) -> SettingsScreenViewModel {
        SettingsScreenViewModel(
            observeOfferedSettings: observeOfferedSettings,
            setSetting: setSetting,
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase()
        )
    }

    private func makeViewModel(showing settings: [Setting]) async -> SettingsScreenViewModel {
        let viewModel = makeViewModel(
            observeOfferedSettings: SpyObserveOfferedSettingsUseCase(settings),
            setSetting: SpySetSettingUseCase()
        )
        viewModel.onAppear()
        await until { viewModel.sections.flatMap(\.rows).count == settings.count }
        return viewModel
    }

    @Test("Settings a guest has become Notifications and Bag, and no Favorites section")
    func guestSectionsExcludeFavorites() async {
        let viewModel = await makeViewModel(showing: Setting.offered(from: Settings([:]), signedIn: false))

        viewModel.onAppear()

        #expect(viewModel.sections.map(\.id) == [.notifications, .bag])
    }

    @Test("Settings a signed-in shopper has become all three sections, Favorites last")
    func signedInSectionsIncludeFavorites() async {
        let viewModel = await makeViewModel(showing: Setting.offered(from: Settings([:]), signedIn: true))

        viewModel.onAppear()

        #expect(viewModel.sections.map(\.id) == [.notifications, .bag, .favorites])
    }

    @Test("A section is shown only where the shopper has a setting in it")
    func emptySectionsAreLeftOut() async {
        let viewModel = await makeViewModel(showing: [Setting(key: .bagChangesSection, isOn: true)])

        viewModel.onAppear()

        #expect(viewModel.sections.map(\.id) == [.bag])
        #expect(viewModel.sections.flatMap(\.rows).map(\.id) == [.bagChangesSection])
    }

    @Test(
        "Every row is worded for the shopper",
        arguments: [
            (SettingKey.pushNotifications, "Push Notifications"),
            (.bagChangesSection, "Show Changes Since You Last Viewed"),
            (.favoritesStockAlertsSection, "Show Stock Alerts")
        ] as [(SettingKey, String)]
    )
    func rowWording(_ example: (SettingKey, String)) async {
        let viewModel = await makeViewModel(showing: Setting.offered(from: Settings([:]), signedIn: true))

        viewModel.onAppear()

        let row = viewModel.sections.flatMap(\.rows).first { $0.id == example.0 }
        #expect(row?.title == example.1)
    }

    @Test("Every row sits in its own key's section", arguments: SettingKey.allCases)
    func rowsSitInTheirOwnSection(_ key: SettingKey) async {
        let viewModel = await makeViewModel(showing: Setting.offered(from: Settings([:]), signedIn: true))

        viewModel.onAppear()

        let section = viewModel.sections.first { $0.rows.contains { $0.id == key } }
        #expect(section?.id == key.section)
    }

    @Test("Every row shows the value it was handed")
    func rowsShowTheValueTheyWereHanded() async {
        let handed = Setting.offered(
            from: Settings([.pushNotifications: true, .bagChangesSection: false]),
            signedIn: true
        )
        let viewModel = await makeViewModel(showing: handed)

        viewModel.onAppear()

        let rows = viewModel.sections.flatMap(\.rows)
        for setting in handed {
            #expect(rows.first { $0.id == setting.key }?.isOn == setting.isOn)
        }
    }

    @Test("It redraws from whatever the shop publishes next")
    func redrawsOnEveryPublish() async {
        let observeOfferedSettings = SpyObserveOfferedSettingsUseCase(
            Setting.offered(from: Settings([:]), signedIn: false)
        )
        let viewModel = makeViewModel(observeOfferedSettings: observeOfferedSettings, setSetting: SpySetSettingUseCase())
        viewModel.onAppear()

        observeOfferedSettings.send(Setting.offered(from: Settings([:]), signedIn: true))
        await until { viewModel.sections.count == 3 }

        #expect(viewModel.sections.map(\.id) == [.notifications, .bag, .favorites])
    }

    @Test("Appearing subscribes only once, however often it happens")
    func subscribesOnce() {
        let observeOfferedSettings = SpyObserveOfferedSettingsUseCase([])
        let viewModel = makeViewModel(observeOfferedSettings: observeOfferedSettings, setSetting: SpySetSettingUseCase())

        viewModel.onAppear()
        viewModel.onAppear()
        viewModel.onAppear()

        #expect(observeOfferedSettings.callCount == 1)
    }

    @Test("Toggling delegates to the use case with that key and the value it was asked for")
    func togglingDelegates() async {
        let setSetting = SpySetSettingUseCase()
        let viewModel = makeViewModel(observeOfferedSettings: SpyObserveOfferedSettingsUseCase([]), setSetting: setSetting)

        viewModel.didToggle(.bagChangesSection, to: false, in: .screen("settings"))
        await viewModel.inFlight?.value

        #expect(setSetting.calls.map(\.key) == [.bagChangesSection])
        #expect(setSetting.calls.map(\.isOn) == [false])
    }

    @Test("A second flip of a setting is ignored while the first is still being written")
    func ignoresASecondFlipWhileTheFirstIsWritten() async {
        let setSetting = SpySetSettingUseCaseThatWaits()
        let viewModel = SettingsScreenViewModel(
            observeOfferedSettings: SpyObserveOfferedSettingsUseCase([]),
            setSetting: setSetting,
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase()
        )

        viewModel.didToggle(.bagChangesSection, to: false, in: .screen("settings"))
        viewModel.didToggle(.bagChangesSection, to: true, in: .screen("settings"))
        await setSetting.asked(1)
        setSetting.answer(.success(()), toAsk: 1)
        await viewModel.inFlight?.value

        #expect(setSetting.calls.map(\.isOn) == [false])
    }

    @Test("A setting can be flipped again once the first flip has been written, and another can be meanwhile")
    func flipsAgainOnceWritten() async {
        let setSetting = SpySetSettingUseCaseThatWaits()
        let viewModel = SettingsScreenViewModel(
            observeOfferedSettings: SpyObserveOfferedSettingsUseCase([]),
            setSetting: setSetting,
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase()
        )

        viewModel.didToggle(.bagChangesSection, to: false, in: .screen("settings"))
        let first = viewModel.inFlight
        viewModel.didToggle(.pushNotifications, to: true, in: .screen("settings"))
        await setSetting.asked(2)
        setSetting.answer(.success(()), toAsk: 1)
        await first?.value
        viewModel.didToggle(.bagChangesSection, to: true, in: .screen("settings"))
        await setSetting.asked(3)

        #expect(setSetting.calls.map(\.key) == [.bagChangesSection, .pushNotifications, .bagChangesSection])
        #expect(setSetting.calls.map(\.isOn) == [false, true, true])
    }
}
