public protocol TrackScreenViewUseCase: Sendable {
    @MainActor
    func callAsFunction(_ screen: String)
}

public protocol TrackElementViewUseCase: Sendable {
    @MainActor
    func callAsFunction(_ element: String, about items: [TrackedItem], in context: TrackingContext)
}

public protocol TrackElementInteractionUseCase: Sendable {
    @MainActor
    func callAsFunction(_ element: String, about items: [TrackedItem], in context: TrackingContext)
}

public protocol TrackEventUseCase: Sendable {
    @MainActor
    func callAsFunction(_ event: TrackingEvent)
}

public protocol RequestTrackingConsentUseCase: Sendable {
    @MainActor
    @discardableResult
    func callAsFunction() async -> TrackingConsentStatus
}
