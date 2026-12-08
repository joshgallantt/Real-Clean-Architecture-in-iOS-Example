public import Foundation
public import Settings
public import Tracking

@MainActor
@Observable
public final class SettingsScreenViewModel {
    @ObservationIgnored public private(set) var inFlight: Task<Void, Never>?
    private(set) var sections: [SettingsSectionModel] = []

    private let observeOfferedSettings: ObserveOfferedSettingsUseCase
    private let setSetting: SetSettingUseCase
    private let trackScreenView: TrackScreenViewUseCase
    private let trackElementInteraction: TrackElementInteractionUseCase
    @ObservationIgnored private var following: [Task<Void, Never>] = []
    @ObservationIgnored private var answering: Set<SettingKey> = []

    public init(
        observeOfferedSettings: ObserveOfferedSettingsUseCase,
        setSetting: SetSettingUseCase,
        trackScreenView: TrackScreenViewUseCase,
        trackElementInteraction: TrackElementInteractionUseCase
    ) {
        self.observeOfferedSettings = observeOfferedSettings
        self.setSetting = setSetting
        self.trackScreenView = trackScreenView
        self.trackElementInteraction = trackElementInteraction
    }

    deinit {
        for task in following {
            task.cancel()
        }
    }

    func onAppear() {
        guard following.isEmpty else { return }

        let offered = observeOfferedSettings()
        following.append(Task { [weak self] in
            for await settings in offered {
                self?.show(settings)
            }
        })
    }

    func didAppear(in context: TrackingContext) {
        trackScreenView(context.screen)
    }

    func didToggle(_ key: SettingKey, to isOn: Bool, in context: TrackingContext) {
        guard !answering.contains(key) else { return }
        answering.insert(key)
        trackElementInteraction(SettingsTrackingPlan.toggle(key, isOn: isOn), about: [], in: context)
        inFlight = Task { [weak self, setSetting] in
            _ = await setSetting(key, isOn: isOn)
            self?.answering.remove(key)
        }
    }

    private func show(_ settings: [Setting]) {
        sections = Self.sectionOrder.compactMap { section in
            let rows = settings
                .filter { $0.key.section == section }
                .map { SettingRow(id: $0.key, title: Self.title(for: $0.key), isOn: $0.isOn) }
            guard !rows.isEmpty else { return nil }
            return SettingsSectionModel(id: section, title: Self.title(for: section), rows: rows)
        }
    }

    private static let sectionOrder: [SettingsSection] = [.notifications, .bag, .favorites]

    private static func title(for section: SettingsSection) -> String {
        switch section {
        case .notifications: "Notifications"
        case .bag: "Bag"
        case .favorites: "Favorites"
        }
    }

    private static func title(for key: SettingKey) -> String {
        switch key {
        case .pushNotifications: "Push Notifications"
        case .bagChangesSection: "Show Changes Since You Last Viewed"
        case .favoritesStockAlertsSection: "Show Stock Alerts"
        }
    }
}
