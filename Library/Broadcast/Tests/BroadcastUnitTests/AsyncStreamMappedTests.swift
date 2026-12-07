import Broadcast
import Testing

@Suite("AsyncStream mapped and distinct", .timeLimit(.minutes(1)))
struct AsyncStreamMappedTests {
    private func all<Value: Sendable>(_ stream: AsyncStream<Value>) async -> [Value] {
        var values: [Value] = []
        for await value in stream {
            values.append(value)
        }
        return values
    }

    private func numbers(_ values: [Int]) -> AsyncStream<Int> {
        AsyncStream { continuation in
            for value in values {
                continuation.yield(value)
            }
            continuation.finish()
        }
    }

    @Test("mapped changes every value, keeps their order, and ends when the source ends")
    func mapped() async {
        #expect(await all(numbers([1, 2, 2, 3]).mapped { $0 * 10 }) == [10, 20, 20, 30])
    }

    @Test("distinct says the first value, then only a value different from the one before")
    func distinct() async {
        #expect(await all(numbers([1, 3, 2, 4, 5, 5, 6, 7]).distinct { $0.isMultiple(of: 2) }) == [false, true, false, true, false])
    }

    @Test("distinct of nothing is nothing")
    func distinctOfNothing() async {
        #expect(await all(numbers([]).distinct { $0 }) == [])
    }

    @Test("when the listener stops, the source is no longer listened to")
    func stopsTheSource() async {
        let (source, continuation) = AsyncStream.makeStream(of: Int.self)
        let (ended, endedContinuation) = AsyncStream.makeStream(of: Void.self)
        continuation.onTermination = { _ in
            endedContinuation.yield()
            endedContinuation.finish()
        }
        let mapped = source.mapped { $0 + 1 }
        continuation.yield(1)

        let listening = Task {
            for await _ in mapped {}
        }
        listening.cancel()
        await listening.value

        #expect(await all(ended).count == 1)
    }
}
