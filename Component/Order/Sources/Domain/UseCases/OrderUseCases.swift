public protocol ObserveOrdersUseCase: Sendable {
    @MainActor
    func callAsFunction() -> AsyncStream<Orders>
}

public protocol PlaceOrderUseCase: Sendable {
    func callAsFunction(_ lines: [OrderLine], attempt: PaymentAttempt) async -> Result<Order, OrderError>
}
