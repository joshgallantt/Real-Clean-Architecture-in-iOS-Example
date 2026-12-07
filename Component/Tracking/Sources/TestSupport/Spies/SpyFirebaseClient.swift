public import TrackingData

@MainActor
public final class SpyFirebaseClient: FirebaseClient {
    public private(set) var events: [FirebaseEventDTO] = []

    public init() {}

    public func logEvent(_ event: FirebaseEventDTO) {
        events.append(event)
    }
}
