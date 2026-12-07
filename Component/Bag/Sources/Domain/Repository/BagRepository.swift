public protocol BagRepository: Sendable {
    @MainActor
    var bag: Bag { get }

    @MainActor
    func bagValues() -> AsyncStream<Bag>

    @MainActor
    func save(_ bag: Bag)
}
