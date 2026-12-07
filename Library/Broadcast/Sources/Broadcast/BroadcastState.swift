public final class BroadcastState<Value: Sendable> {
    private struct Subscriber {
        let receive: (Value) -> Void
        let finish: () -> Void
    }

    public private(set) var value: Value
    private struct Awaited {
        let count: Int
        let reached: () -> Void
    }

    private var subscribers: [Int: Subscriber] = [:]
    private var awaited: [Awaited] = []
    private var ticketed: [ObjectIdentifier: Int] = [:]
    private var endedBeforeSubscribing: Set<ObjectIdentifier> = []
    private var lastSubscription = 0

    public init(_ value: Value) {
        self.value = value
    }

    deinit {
        for subscriber in subscribers.values {
            subscriber.finish()
        }
        for waiting in awaited {
            waiting.reached()
        }
    }

    public var subscriberCount: Int {
        subscribers.count
    }

    public func send(_ value: Value) {
        self.value = value
        for subscriber in subscribers.values {
            subscriber.receive(value)
        }
    }

    public func subscribe(_ continuation: AsyncStream<Value>.Continuation) -> Int {
        continuation.yield(value)
        return add(Subscriber(
            receive: { continuation.yield($0) },
            finish: { continuation.finish() }
        ))
    }

    public func subscribeToChanges(_ continuation: AsyncStream<Value>.Continuation) -> Int {
        add(Subscriber(
            receive: { continuation.yield($0) },
            finish: { continuation.finish() }
        ))
    }

    public func subscribe<Part: Equatable & Sendable>(
        _ continuation: AsyncStream<Part>.Continuation,
        to part: @escaping (Value) -> Part
    ) -> Int {
        var last = part(value)
        continuation.yield(last)
        return add(Subscriber(
            receive: { value in
                let next = part(value)
                guard next != last else { return }
                last = next
                continuation.yield(next)
            },
            finish: { continuation.finish() }
        ))
    }

    public func unsubscribe(_ subscription: Int) {
        subscribers[subscription] = nil
        tellThoseAwaitingTheCount()
    }

    public func subscribe(for ticket: BroadcastTicket, _ subscribing: () -> Int) {
        let ticket = ObjectIdentifier(ticket)
        guard endedBeforeSubscribing.remove(ticket) == nil else { return }
        ticketed[ticket] = subscribing()
    }

    public func end(_ ticket: BroadcastTicket) {
        let ticket = ObjectIdentifier(ticket)
        guard let subscription = ticketed.removeValue(forKey: ticket) else {
            endedBeforeSubscribing.insert(ticket)
            return
        }
        unsubscribe(subscription)
    }

    public func whenSubscriberCount(is count: Int, _ reached: @escaping () -> Void) {
        guard subscribers.count != count else { return reached() }
        awaited.append(Awaited(count: count, reached: reached))
    }

    private func add(_ subscriber: Subscriber) -> Int {
        lastSubscription += 1
        subscribers[lastSubscription] = subscriber
        tellThoseAwaitingTheCount()
        return lastSubscription
    }

    private func tellThoseAwaitingTheCount() {
        let reached = awaited.filter { $0.count == subscribers.count }
        awaited.removeAll { $0.count == subscribers.count }
        for waiting in reached {
            waiting.reached()
        }
    }
}
