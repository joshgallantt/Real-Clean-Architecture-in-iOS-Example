import Broadcast
import Testing

@Suite("BroadcastState")
struct BroadcastStateTests {
    private func heard<Value: Sendable>(_ stream: AsyncStream<Value>, _ count: Int) async -> [Value] {
        var values: [Value] = []
        for await value in stream.prefix(count) {
            values.append(value)
        }
        return values
    }

    @Test("a subscriber hears the current value first")
    func currentFirst() async {
        let state = BroadcastState(1)
        state.send(2)
        let (stream, continuation) = AsyncStream.makeStream(of: Int.self)

        _ = state.subscribe(continuation)

        #expect(await heard(stream, 1) == [2])
        #expect(state.value == 2)
    }

    @Test("every subscriber hears every later value, in order")
    func everyChangeInOrder() async {
        let state = BroadcastState(0)
        let (first, firstContinuation) = AsyncStream.makeStream(of: Int.self)
        let (second, secondContinuation) = AsyncStream.makeStream(of: Int.self)
        _ = state.subscribe(firstContinuation)
        _ = state.subscribe(secondContinuation)

        for number in 1...100 {
            state.send(number)
        }

        #expect(await heard(first, 101) == Array(0...100))
        #expect(await heard(second, 101) == Array(0...100))
    }

    @Test("a subscriber to changes hears every later value and not the current one")
    func changesOnly() async {
        let state = BroadcastState(1)
        let (stream, continuation) = AsyncStream.makeStream(of: Int.self)
        _ = state.subscribeToChanges(continuation)

        state.send(2)
        state.send(3)

        #expect(await heard(stream, 2) == [2, 3])
    }

    @Test("a value sent twice is heard twice")
    func repeats() async {
        let state = BroadcastState("a")
        let (stream, continuation) = AsyncStream.makeStream(of: String.self)
        _ = state.subscribe(continuation)

        state.send("a")
        state.send("b")

        #expect(await heard(stream, 3) == ["a", "a", "b"])
    }

    @Test("a subscriber taken away hears nothing more and is no longer counted")
    func unsubscribed() async {
        let state = BroadcastState(0)
        let (stream, continuation) = AsyncStream.makeStream(of: Int.self)
        let subscription = state.subscribe(continuation)
        #expect(state.subscriberCount == 1)

        state.unsubscribe(subscription)
        state.send(1)
        continuation.finish()

        #expect(state.subscriberCount == 0)
        #expect(await heard(stream, 2) == [0])
    }

    @Test("a subscriber whose stream ended before it subscribed is never counted")
    func endedBeforeSubscribing() {
        let state = BroadcastState(0)
        let (_, continuation) = AsyncStream.makeStream(of: Int.self)
        let ticket = BroadcastTicket()

        state.end(ticket)
        state.subscribe(for: ticket) { state.subscribe(continuation) }

        #expect(state.subscriberCount == 0)
    }

    @Test("a subscriber whose stream ends after it subscribed is taken away")
    func endedAfterSubscribing() {
        let state = BroadcastState(0)
        let (_, continuation) = AsyncStream.makeStream(of: Int.self)
        let ticket = BroadcastTicket()

        state.subscribe(for: ticket) { state.subscribe(continuation) }
        #expect(state.subscriberCount == 1)
        state.end(ticket)

        #expect(state.subscriberCount == 0)
    }

    @Test("a part of the value is heard only when it becomes different")
    func partWithoutRepeats() async {
        let state = BroadcastState([1])
        let (stream, continuation) = AsyncStream.makeStream(of: Bool.self)
        _ = state.subscribe(continuation) { $0.contains(7) }

        state.send([1, 2])
        state.send([7])
        state.send([7, 8])
        state.send([])
        state.send([3])
        state.send([7])

        #expect(await heard(stream, 4) == [false, true, false, true])
    }

    @Test("its subscribers' streams end when it goes away")
    func endsWithIt() async {
        let (stream, continuation) = AsyncStream.makeStream(of: Int.self)
        do {
            let state = BroadcastState(5)
            _ = state.subscribe(continuation)
            state.send(6)
        }

        var values: [Int] = []
        for await value in stream {
            values.append(value)
        }
        #expect(values == [5, 6])
    }
}
