public import SearchHistory
public import SearchHistoryData
public import Session

public struct SearchHistoryDI {
    public let viewSearchHistoryUseCase: ViewSearchHistoryUseCase
    public let recordSearchUseCase: RecordSearchUseCase
    public let clearSearchHistoryUseCase: ClearSearchHistoryUseCase

    @MainActor
    public init(store: SearchHistoryStore, checkSession: CheckSessionUseCase) {
        let repository = DefaultSearchHistoryRepository(store: store, session: { checkSession() })
        self.viewSearchHistoryUseCase = DefaultViewSearchHistoryUseCase(repository: repository)
        self.recordSearchUseCase = DefaultRecordSearchUseCase(repository: repository)
        self.clearSearchHistoryUseCase = DefaultClearSearchHistoryUseCase(repository: repository)
    }
}
