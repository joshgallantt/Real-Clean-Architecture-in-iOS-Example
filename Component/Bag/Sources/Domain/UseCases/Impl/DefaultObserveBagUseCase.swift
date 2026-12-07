public struct DefaultObserveBagUseCase: ObserveBagUseCase {
    private let repository: BagRepository

    public init(repository: BagRepository) {
        self.repository = repository
    }

    @MainActor
    public func callAsFunction() -> AsyncStream<Bag> {
        repository.bagValues()
    }
}
