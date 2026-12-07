public protocol LoggerClient: Sendable {
    @MainActor
    func log(_ line: String)
}
