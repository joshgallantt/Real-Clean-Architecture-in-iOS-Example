import Broadcast
import Testing

@Suite("Broadcast", .timeLimit(.minutes(1)))
struct BroadcastTests {
    private func heard<Value: Sendable>(_ stream: AsyncStream<Value>, _ count: Int) async -> [Value] {
        var values: [Value] = []
        for await value in stream.prefix(count) {
            values.append(value)
        }
        return values
    }

    private func heardOnSubscribing<Value: Sendable>(_ stream: AsyncStream<Value>) async -> [Value] {
        await heard(stream, 1)
    }

    @Test("a subscriber hears the current value first")
    func currentFirst() async {
        let broadcast = Broadcast("now")

        #expect(await heard(broadcast.values(), 1) == ["now"])
        #expect(await broadcast.value == "now")
    }

    @Test("a later subscriber hears what the value has become, not what it was")
    func currentWhenSubscribing() async {
        let broadcast = Broadcast(1)
        await broadcast.send(2)

        #expect(await heard(broadcast.values(), 1) == [2])
    }

    @Test("a subscriber hears a change made straight after it subscribed, after the value there was")
    func changeStraightAfterSubscribing() async {
        for _ in 1...500 {
            let broadcast = Broadcast(1)
            let stream = broadcast.values()

            await broadcast.send(2)

            #expect(await heard(stream, 2) == [1, 2])
        }
    }

    @Test("a subscriber to changes hears every later value and not the current one")
    func changesOnly() async {
        for _ in 1...500 {
            let broadcast = Broadcast(1)
            let stream = broadcast.changes()

            await broadcast.send(2)
            await broadcast.send(3)

            #expect(await heard(stream, 2) == [2, 3])
        }
    }

    @Test("every subscriber hears every change, in order")
    func everyChangeInOrder() async {
        let broadcast = Broadcast(0)
        let first = broadcast.values()
        let second = broadcast.values()
        let firstOnSubscribing = await heardOnSubscribing(first)
        let secondOnSubscribing = await heardOnSubscribing(second)

        for number in 1...200 {
            await broadcast.send(number)
        }

        #expect(firstOnSubscribing + (await heard(first, 200)) == Array(0...200))
        #expect(secondOnSubscribing + (await heard(second, 200)) == Array(0...200))
    }

    @Test("an update changes the value in one step, tells subscribers, and answers")
    func update() async {
        let broadcast = Broadcast([1])
        let stream = broadcast.values()
        let onSubscribing = await heardOnSubscribing(stream)

        let count = await broadcast.update { numbers in
            numbers.append(2)
            return numbers.count
        }

        #expect(count == 2)
        #expect(await broadcast.value == [1, 2])
        #expect(onSubscribing + (await heard(stream, 1)) == [[1], [1, 2]])
    }

    @Test("an update that throws changes nothing and tells nobody")
    func failedUpdate() async {
        struct Refused: Error {}
        let broadcast = Broadcast(1)
        let stream = broadcast.values()
        let onSubscribing = await heardOnSubscribing(stream)

        await #expect(throws: Refused.self) {
            try await broadcast.update { number in
                number = 99
                throw Refused()
            }
        }
        await broadcast.send(2)

        #expect(onSubscribing + (await heard(stream, 1)) == [1, 2])
    }

    @Test("changes made at the same time are all heard, each once, in the order they were made")
    func concurrentChanges() async {
        let broadcast = Broadcast(0)
        let stream = broadcast.values()
        let onSubscribing = await heardOnSubscribing(stream)

        await withTaskGroup(of: Void.self) { group in
            for _ in 1...1000 {
                group.addTask {
                    await broadcast.update { $0 += 1 }
                }
            }
        }

        #expect(onSubscribing + (await heard(stream, 1000)) == Array(0...1000))
        #expect(await broadcast.value == 1000)
    }

    @Test("a subscriber that stops listening is removed")
    func cancelledSubscriberIsRemoved() async {
        let broadcast = Broadcast(0)
        let stream = broadcast.values()
        await broadcast.subscriberCount(becomes: 1)

        let listening = Task {
            for await _ in stream {}
        }
        listening.cancel()
        await listening.value

        await broadcast.subscriberCount(becomes: 0)
        #expect(await broadcast.subscriberCount == 0)
    }

    @Test("a subscriber that stops listening does not stop the others")
    func othersKeepListening() async {
        let broadcast = Broadcast(0)
        let stays = broadcast.values()
        let leaves = broadcast.values()
        await broadcast.subscriberCount(becomes: 2)

        let leaving = Task {
            for await _ in leaves {}
        }
        leaving.cancel()
        await leaving.value
        await broadcast.subscriberCount(becomes: 1)
        await broadcast.send(1)

        #expect(await heard(stays, 2) == [0, 1])
    }

    @Test("a part of the value is heard first as it is, then only when it becomes different")
    func partWithoutRepeats() async {
        let broadcast = Broadcast<Set<String>>(["a"])
        let stream = broadcast.values { $0.contains("x") }
        let onSubscribing = await heardOnSubscribing(stream)

        await broadcast.send(["a", "b"])
        await broadcast.send(["x"])
        await broadcast.send(["x", "y"])
        await broadcast.send([])
        await broadcast.send(["x"])

        #expect(onSubscribing + (await heard(stream, 3)) == [false, true, false, true])
    }

    @Test("its subscribers' streams end when it goes away")
    func endsWithIt() async {
        var stream = AsyncStream<Int> { $0.finish() }
        var values: [Int] = []
        do {
            let broadcast = Broadcast(1)
            stream = broadcast.values()
            values = await heardOnSubscribing(stream)
        }

        for await value in stream {
            values.append(value)
        }
        #expect(values == [1])
    }
}
