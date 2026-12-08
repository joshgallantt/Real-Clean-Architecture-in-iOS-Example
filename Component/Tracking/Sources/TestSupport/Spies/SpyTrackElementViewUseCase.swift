public import Tracking

@MainActor
public final class SpyTrackElementViewUseCase: TrackElementViewUseCase {
    public init() {}

    public private(set) var events: [TrackingEvent] = []

    public func callAsFunction(_ element: String, about items: [TrackedItem], in context: TrackingContext) {
        events.append(TrackingEvent(name: .elementViewed, context: context, items: items, properties: ["element": element]))
    }
}
