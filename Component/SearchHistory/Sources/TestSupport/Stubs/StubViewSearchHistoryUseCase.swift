import Product
public import SearchHistory

@MainActor
public final class StubViewSearchHistoryUseCase: ViewSearchHistoryUseCase {
    public init() {}

    public var history = SearchHistory(terms: [])

    public func callAsFunction() -> SearchHistory { history }
}
