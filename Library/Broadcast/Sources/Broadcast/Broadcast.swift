public actor Broadcast<Value: Sendable> {
    private let state: BroadcastState<Value>

    public init(_ value: Value) {
        state = BroadcastState(value)
    }

    public var value: Value {
        state.value
    }

    public var subscriberCount: Int {
        state.subscriberCount
    }

    public func subscriberCount(becomes count: Int) async {
        await withCheckedContinuation { reached in
            state.whenSubscriberCount(is: count) { reached.resume() }
        }
    }

    public func send(_ value: Value) {
        state.send(value)
    }

    public func update<Result: Sendable>(_ change: @Sendable (inout Value) throws -> Result) rethrows -> Result {
        var changed = state.value
        let result = try change(&changed)
        state.send(changed)
        return result
    }

    public nonisolated func values() -> AsyncStream<Value> {
        let (stream, continuation) = AsyncStream.makeStream(of: Value.self)
        let ticket = ending(continuation)
        Task.immediate { await subscribe(ticket) { $0.subscribe(continuation) } }
        return stream
    }

    public nonisolated func values<Part: Equatable & Sendable>(
        _ part: @escaping @Sendable (Value) -> Part
    ) -> AsyncStream<Part> {
        let (stream, continuation) = AsyncStream.makeStream(of: Part.self)
        let ticket = ending(continuation)
        Task.immediate { await subscribe(ticket) { $0.subscribe(continuation, to: part) } }
        return stream
    }

    public nonisolated func changes() -> AsyncStream<Value> {
        let (stream, continuation) = AsyncStream.makeStream(of: Value.self)
        let ticket = ending(continuation)
        Task.immediate { await subscribe(ticket) { $0.subscribeToChanges(continuation) } }
        return stream
    }

    private nonisolated func ending<Element>(_ continuation: AsyncStream<Element>.Continuation) -> BroadcastTicket {
        let ticket = BroadcastTicket()
        continuation.onTermination = { [weak self] _ in
            Task { await self?.end(ticket) }
        }
        return ticket
    }

    private func subscribe(_ ticket: BroadcastTicket, _ subscribing: @Sendable (BroadcastState<Value>) -> Int) {
        state.subscribe(for: ticket) { subscribing(state) }
    }

    private func end(_ ticket: BroadcastTicket) {
        state.end(ticket)
    }
}
