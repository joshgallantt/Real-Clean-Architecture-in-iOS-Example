import Observation
import TestClock
import Testing

@Suite("A clock a test moves by hand", .timeLimit(.minutes(1)))
struct TestClockTests {
    @Test("a sleep ends once the clock has been moved on by as long as it asked for")
    func wakesWhenDue() async throws {
        let clock = TestClock()
        let sleeping = Task { try await clock.sleep(for: .seconds(3)) }
        await clock.sleepBegins()

        await clock.advance(by: .seconds(3))

        try await sleeping.value
        #expect(await clock.sleepers == 0)
    }

    @Test("a sleep goes on while the clock has not reached its end")
    func staysAsleepUntilDue() async throws {
        let clock = TestClock()
        let sleeping = Task { try await clock.sleep(for: .seconds(3)) }
        await clock.sleepBegins()

        await clock.advance(by: .milliseconds(2999))
        #expect(await clock.sleepers == 1)

        await clock.advance(by: .milliseconds(1))
        try await sleeping.value
        #expect(await clock.sleepers == 0)
    }

    @Test("moving the clock on moves what it says the time is")
    func tellsTheTime() async {
        let clock = TestClock()
        let start = clock.now

        await clock.advance(by: .milliseconds(1500))
        await clock.advance(by: .milliseconds(500))

        #expect(start.duration(to: clock.now) == .seconds(2))
    }

    @Test("a sleep is measured from when it began, not from when the clock was made")
    func measuredFromItsStart() async throws {
        let clock = TestClock()
        await clock.advance(by: .seconds(10))
        let sleeping = Task { try await clock.sleep(for: .seconds(1)) }
        await clock.sleepBegins()
        #expect(await clock.sleepers == 1)

        await clock.advance(by: .seconds(1))

        try await sleeping.value
    }

    @Test("sleeps that are due wake in the order they were due")
    func wakesInOrder() async throws {
        let clock = TestClock()
        let (woken, wake) = AsyncStream<Int>.makeStream()
        let later = Task {
            try await clock.sleep(for: .seconds(2))
            wake.yield(2)
        }
        await clock.sleepBegins()
        let sooner = Task {
            try await clock.sleep(for: .seconds(1))
            wake.yield(1)
        }
        await clock.sleepBegins()

        await clock.advance(by: .seconds(1))
        try await sooner.value
        await clock.advance(by: .seconds(1))
        try await later.value
        wake.finish()

        var order: [Int] = []
        for await number in woken {
            order.append(number)
        }
        #expect(order == [1, 2])
    }

    @Test("a cancelled sleep throws and is no longer waiting")
    func cancelled() async {
        let clock = TestClock()
        let sleeping = Task { try await clock.sleep(for: .seconds(3)) }
        await clock.sleepBegins()

        sleeping.cancel()

        await #expect(throws: CancellationError.self) { try await sleeping.value }
        #expect(await clock.sleepers == 0)
    }

    @Test("a sleep cancelled before the clock reaches its end throws even when the clock then passes it")
    func cancelledThenPassed() async {
        let clock = TestClock()
        let sleeping = Task { try await clock.sleep(for: .seconds(3)) }
        await clock.sleepBegins()

        sleeping.cancel()
        await clock.advance(by: .seconds(3))

        await #expect(throws: CancellationError.self) { try await sleeping.value }
    }

    @Test("a sleep that asks for no time at all returns at once")
    func noTime() async throws {
        let clock = TestClock()

        try await clock.sleep(for: .zero)

        #expect(await clock.sleepers == 0)
    }

    @Test("waiting for a sleep to begin waits for the next one, not one that began and ended before")
    func waitsForTheNextSleep() async throws {
        let clock = TestClock()
        let first = Task { try await clock.sleep(for: .seconds(1)) }
        await clock.sleepBegins()
        await clock.advance(by: .seconds(1))
        try await first.value
        let second = Task { try await clock.sleep(for: .seconds(1)) }

        await clock.sleepBegins()

        #expect(await clock.sleepers == 1)
        await clock.advance(by: .seconds(1))
        try await second.value
    }
}

@MainActor
@Observable
private final class Counter {
    var count = 0
}

@MainActor
@Suite("Waiting until something observable has come true", .timeLimit(.minutes(1)))
struct UntilTests {
    @Test("it returns at once when it is already true")
    func alreadyTrue() async {
        let counter = Counter()

        await until { counter.count == 0 }

        #expect(counter.count == 0)
    }

    @Test("it waits for a change made later")
    func changesLater() async {
        let counter = Counter()
        let waiting = Task.immediate { await until { counter.count == 2 } }

        counter.count = 1
        counter.count = 2
        await waiting.value

        #expect(counter.count == 2)
    }
}

@MainActor
@Suite("Holding answers back until a test gives them", .timeLimit(.minutes(1)))
struct HeldAnswersTests {
    @Test("an ask waits for its own answer, whichever order the answers are given in")
    func answeredOutOfOrder() async {
        let held = HeldAnswers<String>()
        let first = Task.immediate { await held.answer() }
        let second = Task.immediate { await held.answer() }
        await held.asked(2)

        held.give("later", toAsk: 2)
        held.give("earlier", toAsk: 1)

        #expect(await first.value == "earlier")
        #expect(await second.value == "later")
        #expect(held.asks == 2)
    }

    @Test("waiting for an ask that has already come returns at once")
    func alreadyAsked() async {
        let held = HeldAnswers<Int>()
        let asking = Task.immediate { await held.answer() }

        await held.asked(1)
        held.give(7, toAsk: 1)

        #expect(await asking.value == 7)
    }

    @Test("waiting for an ask returns when it comes")
    func askedLater() async {
        let held = HeldAnswers<Int>()
        let waiting = Task.immediate { await held.asked(1) }

        let asking = Task.immediate { await held.answer() }
        await waiting.value
        held.give(3, toAsk: 1)

        #expect(await asking.value == 3)
    }
}
