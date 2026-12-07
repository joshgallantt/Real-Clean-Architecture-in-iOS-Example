import Settings
import Tracking
import TrackingTestSupport
import SettingsTestSupport
import SnapshotTestSupport
import SwiftUI
import Testing
@testable import SettingsUI
import SnapshotTesting

/// The doubles come from a TestSupport module rather than a second copy here.
/// Xcode refuses a test target that depends on another test target, so code two
/// suites both need has to be an ordinary module; `@testable` reaches its
/// internal types, so nothing had to be made public to share it.
@MainActor
@Test("The settings screen lists every setting with its switch")
func theSettingsScreenListsEverySetting() {
    let screen = SettingsScreenView(
        viewModel: SettingsScreenViewModel(
            observeOfferedSettings: SpyObserveOfferedSettingsUseCase([
                Setting(key: .pushNotifications, isOn: true),
                Setting(key: .bagChangesSection, isOn: false),
                Setting(key: .favoritesStockAlertsSection, isOn: true)
            ]),
            setSetting: SpySetSettingUseCase(),
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase()
        )
    )

    assertSnapshots(of: screen, layout: .device(config: .iPhone13))
}

@MainActor
@Test("A settings screen with nothing to offer still renders its frame")
func anEmptySettingsScreenStillRenders() {
    let screen = SettingsScreenView(
        viewModel: SettingsScreenViewModel(
            observeOfferedSettings: SpyObserveOfferedSettingsUseCase(),
            setSetting: SpySetSettingUseCase(),
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase()
        )
    )

    assertSnapshots(of: screen, layout: .device(config: .iPhone13))
}
