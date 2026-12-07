public import SearchHistory
public import SearchHistoryData
public import Session

public struct SearchHistoryDI {
    public let getSearchHistoryUseCase: GetSearchHistoryUseCase
    public let recordSearchUseCase: RecordSearchUseCase
    public let clearSearchHistoryUseCase: ClearSearchHistoryUseCase

    @MainActor
    public init(store: SearchHistoryStore, getSession: GetSessionUseCase) {
        let repository = DefaultSearchHistoryRepository(store: store, session: { getSession() })
        self.getSearchHistoryUseCase = DefaultGetSearchHistoryUseCase(repository: repository)
        self.recordSearchUseCase = DefaultRecordSearchUseCase(repository: repository)
        self.clearSearchHistoryUseCase = DefaultClearSearchHistoryUseCase(repository: repository)
    }
}
