public struct DefaultTrackElementViewUseCase: TrackElementViewUseCase {
    private let trackEvent: TrackEventUseCase

    public init(trackEvent: TrackEventUseCase) {
        self.trackEvent = trackEvent
    }

    @MainActor
    public func callAsFunction(_ element: String, about items: [TrackedItem], in context: TrackingContext) {
        trackEvent(TrackingEvent(name: .elementViewed, context: context, items: items, properties: ["element": element]))
    }
}
