public protocol MParticleClient: Sendable {
    @MainActor
    func logEvent(_ event: MParticleEventDTO)
}
