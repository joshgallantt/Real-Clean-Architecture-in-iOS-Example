public protocol SetBagItemUseCase: Sendable {
    @MainActor
    func callAsFunction(_ item: BagItem)
}

public protocol CheckBagUseCase: Sendable {
    func callAsFunction() async -> CheckedBag
}

public protocol ObserveBagUseCase: Sendable {
    @MainActor
    func callAsFunction() -> AsyncStream<Bag>
}
