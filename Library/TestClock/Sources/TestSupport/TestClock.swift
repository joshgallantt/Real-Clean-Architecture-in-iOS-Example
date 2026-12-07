public struct TestClock: Clock {
    public struct Instant: InstantProtocol {
        let sinceStart: Duration

        public func advanced(by duration: Duration) -> Instant {
            Instant(sinceStart: sinceStart + duration)
        }

        public func duration(to other: Instant) -> Duration {
            other.sinceStart - sinceStart
        }

        public static func < (earlier: Instant, later: Instant) -> Bool {
            earlier.sinceStart < later.sinceStart
        }
    }

    private let timeline = Timeline()

    public init() {}

    public var now: Instant {
        Instant(sinceStart: timeline.elapsed)
    }

    public var minimumResolution: Duration {
        .nanoseconds(1)
    }

    public var sleepers: Int {
        get async { await timeline.sleepers }
    }

    public func sleep(until deadline: Instant, tolerance: Duration?) async throws {
        try await timeline.sleep(until: deadline.sinceStart)
    }

    public func advance(by duration: Duration) async {
        await timeline.advance(by: duration)
    }

    public func sleepBegins() async {
        await timeline.nextSleepBegins()
    }
}
