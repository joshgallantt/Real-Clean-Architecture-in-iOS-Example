public import Product

public protocol ClearSearchHistoryUseCase: Sendable {
    @MainActor
    func callAsFunction()
}

public protocol ViewSearchHistoryUseCase: Sendable {
    @MainActor
    func callAsFunction() -> SearchHistory
}

public protocol RecordSearchUseCase: Sendable {
    @MainActor
    func callAsFunction(_ term: SearchTerm)
}
