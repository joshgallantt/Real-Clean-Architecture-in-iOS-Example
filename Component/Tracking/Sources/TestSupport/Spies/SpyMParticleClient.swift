public import TrackingData

@MainActor
public final class SpyMParticleClient: MParticleClient {
    public private(set) var events: [MParticleEventDTO] = []

    public init() {}

    public func logEvent(_ event: MParticleEventDTO) {
        events.append(event)
    }
}
