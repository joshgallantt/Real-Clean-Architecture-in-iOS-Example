extension AsyncStream where Element: Sendable {
    public func mapped<Mapped: Sendable>(
        _ transform: @escaping @Sendable (Element) -> Mapped
    ) -> AsyncStream<Mapped> {
        let (stream, continuation) = AsyncStream<Mapped>.makeStream()
        let pump = Task {
            for await element in self {
                continuation.yield(transform(element))
            }
            continuation.finish()
        }
        continuation.onTermination = { _ in pump.cancel() }
        return stream
    }

    public func distinct<Part: Equatable & Sendable>(
        _ part: @escaping @Sendable (Element) -> Part
    ) -> AsyncStream<Part> {
        let (stream, continuation) = AsyncStream<Part>.makeStream()
        let pump = Task {
            var iterator = makeAsyncIterator()
            guard let first = await iterator.next() else {
                continuation.finish()
                return
            }
            var last = part(first)
            continuation.yield(last)
            while let element = await iterator.next() {
                let next = part(element)
                guard next != last else { continue }
                last = next
                continuation.yield(next)
            }
            continuation.finish()
        }
        continuation.onTermination = { _ in pump.cancel() }
        return stream
    }
}
