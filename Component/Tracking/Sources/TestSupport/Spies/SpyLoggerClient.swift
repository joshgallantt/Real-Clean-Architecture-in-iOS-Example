public import TrackingData

@MainActor
public final class SpyLoggerClient: LoggerClient {
    public private(set) var lines: [String] = []

    public init() {}

    public func log(_ line: String) {
        lines.append(line)
    }
}
