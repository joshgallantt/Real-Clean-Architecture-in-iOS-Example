import SwiftUI

protocol TrackingTime: Sendable {
    @MainActor
    var instant: ContinuousClock.Instant { get }
}

extension EnvironmentValues {
    @Entry var trackingTime: any TrackingTime = SystemTrackingTime()
}
