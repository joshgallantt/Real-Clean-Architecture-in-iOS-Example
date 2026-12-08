import Settings
import Tracking
import TrackingTestSupport
import SettingsTestSupport
import SnapshotTestSupport
import SwiftUI
import TestClock
import Testing
@testable import SettingsUI
import SnapshotTesting

@MainActor
@Test("The settings screen lists every setting with its switch")
func theSettingsScreenListsEverySetting() async {
    let viewModel = SettingsScreenViewModel(
        observeOfferedSettings: SpyObserveOfferedSettingsUseCase([
            Setting(key: .pushNotifications, isOn: true),
            Setting(key: .bagChangesSection, isOn: false),
            Setting(key: .favoritesStockAlertsSection, isOn: true)
        ]),
        setSetting: SpySetSettingUseCase(),
        trackScreenView: SpyTrackScreenViewUseCase(),
        trackElementInteraction: SpyTrackElementInteractionUseCase()
    )
    viewModel.onAppear()
    await until { viewModel.sections.count == 3 }
    let screen = SettingsScreenView(viewModel: viewModel)

    assertSnapshots(
        of: screen,
        layout: .device(config: .iPhone13),
        fileID: #fileID,
        file: #filePath,
        testName: #function,
        line: #line,
        column: #column
    )
}

@MainActor
@Test("A settings screen with nothing to offer still renders its frame")
func anEmptySettingsScreenStillRenders() {
    let screen = SettingsScreenView(
        viewModel: SettingsScreenViewModel(
            observeOfferedSettings: SpyObserveOfferedSettingsUseCase([]),
            setSetting: SpySetSettingUseCase(),
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase()
        )
    )

    assertSnapshots(
        of: screen,
        layout: .device(config: .iPhone13),
        fileID: #fileID,
        file: #filePath,
        testName: #function,
        line: #line,
        column: #column
    )
}
