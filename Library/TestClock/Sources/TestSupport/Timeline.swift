import Synchronization

actor Timeline {
    private struct Sleeper {
        let deadline: Duration
        let wake: CheckedContinuation<Void, any Error>
    }

    private struct Counting {
        let count: Int
        let reached: CheckedContinuation<Void, Never>
    }

    private let nanosecondsElapsed = Atomic<Int64>(0)
    private var sleeping: [Int: Sleeper] = [:]
    private var sleepsBegun = 0
    private var sleepsAwaited = 0
    private var counting: [Counting] = []

    nonisolated var elapsed: Duration {
        .nanoseconds(nanosecondsElapsed.load(ordering: .sequentiallyConsistent))
    }

    var sleepers: Int {
        sleeping.count
    }

    func sleep(until deadline: Duration) async throws {
        sleepsBegun += 1
        let number = sleepsBegun
        guard deadline > elapsed else {
            tellThoseCounting()
            return try Task.checkCancellation()
        }
        try await withTaskCancellationHandler {
            try await untilWoken(number, at: deadline)
        } onCancel: {
            Task { await self.cancel(number) }
        }
        try Task.checkCancellation()
    }

    func advance(by duration: Duration) {
        let now = elapsed + duration
        nanosecondsElapsed.store(nanoseconds(in: now), ordering: .sequentiallyConsistent)
        let due = sleeping
            .filter { $0.value.deadline <= now }
            .sorted { ($0.value.deadline, $0.key) < ($1.value.deadline, $1.key) }
        for (number, sleeper) in due {
            sleeping[number] = nil
            sleeper.wake.resume()
        }
    }

    func nextSleepBegins() async {
        sleepsAwaited += 1
        let count = sleepsAwaited
        guard sleepsBegun < count else { return }
        await withCheckedContinuation { reached in
            counting.append(Counting(count: count, reached: reached))
        }
    }

    private func untilWoken(_ number: Int, at deadline: Duration) async throws {
        try await withCheckedThrowingContinuation { (wake: CheckedContinuation<Void, any Error>) in
            if Task.isCancelled {
                wake.resume(throwing: CancellationError())
            } else {
                sleeping[number] = Sleeper(deadline: deadline, wake: wake)
            }
            tellThoseCounting()
        }
    }

    private func cancel(_ number: Int) {
        sleeping.removeValue(forKey: number)?.wake.resume(throwing: CancellationError())
    }

    private func tellThoseCounting() {
        let reached = counting.filter { $0.count <= sleepsBegun }
        counting.removeAll { $0.count <= sleepsBegun }
        for waiting in reached {
            waiting.reached.resume()
        }
    }

    private func nanoseconds(in duration: Duration) -> Int64 {
        let parts = duration.components
        return parts.seconds * 1_000_000_000 + parts.attoseconds / 1_000_000_000
    }
}
