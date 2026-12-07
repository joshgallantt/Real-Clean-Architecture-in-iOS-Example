public protocol OrderRepository: Sendable {
    @MainActor
    func ordersValues() -> AsyncStream<Orders>

    @MainActor
    func save(_ order: Order)
}
