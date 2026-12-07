@MainActor
public final class MainBroadcast<Value: Sendable> {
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

    public func values() -> AsyncStream<Value> {
        let (stream, continuation) = AsyncStream.makeStream(of: Value.self)
        let subscription = state.subscribe(continuation)
        continuation.onTermination = { [weak self] _ in
            Task { @MainActor in self?.state.unsubscribe(subscription) }
        }
        return stream
    }

    public func values<Part: Equatable & Sendable>(_ part: @escaping (Value) -> Part) -> AsyncStream<Part> {
        let (stream, continuation) = AsyncStream.makeStream(of: Part.self)
        let subscription = state.subscribe(continuation, to: part)
        continuation.onTermination = { [weak self] _ in
            Task { @MainActor in self?.state.unsubscribe(subscription) }
        }
        return stream
    }
}
