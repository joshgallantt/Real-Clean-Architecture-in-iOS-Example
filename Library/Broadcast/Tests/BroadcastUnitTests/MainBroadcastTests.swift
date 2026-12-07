import Broadcast
import Testing

@MainActor
@Suite("MainBroadcast", .timeLimit(.minutes(1)))
struct MainBroadcastTests {
    private func heard<Value: Sendable>(_ stream: AsyncStream<Value>, _ count: Int) async -> [Value] {
        var values: [Value] = []
        for await value in stream.prefix(count) {
            values.append(value)
        }
        return values
    }

    @Test("its value can be read at once, and a subscriber hears it first")
    func currentFirst() async {
        let broadcast = MainBroadcast(3)
        broadcast.send(4)

        #expect(broadcast.value == 4)
        #expect(await heard(broadcast.values(), 1) == [4])
    }

    @Test("a subscriber hears every change made after it subscribed, in order")
    func everyChangeInOrder() async {
        let broadcast = MainBroadcast(0)
        let first = broadcast.values()
        let second = broadcast.values()

        for number in 1...100 {
            broadcast.send(number)
        }

        #expect(await heard(first, 101) == Array(0...100))
        #expect(await heard(second, 101) == Array(0...100))
    }

    @Test("a subscriber that stops listening is removed")
    func cancelledSubscriberIsRemoved() async {
        let broadcast = MainBroadcast(0)
        let stream = broadcast.values()
        #expect(broadcast.subscriberCount == 1)

        let listening = Task {
            for await _ in stream {}
        }
        listening.cancel()
        await listening.value
        await broadcast.subscriberCount(becomes: 0)

        #expect(broadcast.subscriberCount == 0)
    }

    @Test("a part of the value is heard only when it becomes different")
    func partWithoutRepeats() async {
        let broadcast = MainBroadcast([1])
        let stream = broadcast.values { $0.count }

        broadcast.send([2])
        broadcast.send([2, 3])
        broadcast.send([4, 5])
        broadcast.send([])

        #expect(await heard(stream, 3) == [1, 2, 0])
    }
}
