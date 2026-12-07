public protocol FirebaseClient: Sendable {
    @MainActor
    func logEvent(_ event: FirebaseEventDTO)
}
