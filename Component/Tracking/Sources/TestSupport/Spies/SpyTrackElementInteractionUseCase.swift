public import Tracking

@MainActor
public final class SpyTrackElementInteractionUseCase: TrackElementInteractionUseCase {
    public init() {}

    public private(set) var events: [TrackingEvent] = []

    public func callAsFunction(_ element: String, about items: [TrackedItem], in context: TrackingContext) {
        events.append(TrackingEvent(name: .elementSelected, context: context, items: items, properties: ["element": element]))
    }
}
