public import Foundation
public import Product
public import SearchHistory
public import Tracking
import TrackingUI

@MainActor
@Observable
public final class SearchingViewModel {
    @ObservationIgnored public private(set) var inFlight: Task<Void, Never>?
    private(set) var history = SearchHistory()
    private(set) var suggestions: [Product] = []
    private(set) var isSuggesting: Bool = false

    private let getSearchHistory: GetSearchHistoryUseCase
    private let clearSearchHistory: ClearSearchHistoryUseCase
    private let browseCatalog: BrowseCatalogUseCase
    private let trackElementView: TrackElementViewUseCase
    private let trackElementInteraction: TrackElementInteractionUseCase
    private let clock: any Clock<Duration>
    private let pauseBeforeSuggesting: Duration = .milliseconds(300)

    public init(
        getSearchHistory: GetSearchHistoryUseCase,
        clearSearchHistory: ClearSearchHistoryUseCase,
        browseCatalog: BrowseCatalogUseCase,
        trackElementView: TrackElementViewUseCase,
        trackElementInteraction: TrackElementInteractionUseCase,
        clock: any Clock<Duration>
    ) {
        self.getSearchHistory = getSearchHistory
        self.clearSearchHistory = clearSearchHistory
        self.browseCatalog = browseCatalog
        self.trackElementView = trackElementView
        self.trackElementInteraction = trackElementInteraction
        self.clock = clock
    }

    func onAppear() async {
        history = getSearchHistory()
    }

    func queryChanged(_ typed: String) {
        inFlight?.cancel()

        guard let term = SearchTerm(typed) else {
            suggestions = []
            return
        }

        inFlight = Task {
            try? await clock.sleep(for: pauseBeforeSuggesting)
            guard !Task.isCancelled else { return }

            isSuggesting = true
            defer { isSuggesting = false }

            if case .success(let products) = await browseCatalog(matching: .search(term, page: 0, pageSize: 10)) {
                guard !Task.isCancelled else { return }
                suggestions = products
            }
        }
    }

    func clearHistory(in context: TrackingContext) {
        trackElementInteraction(SearchTrackingPlan.clearHistory, in: context)
        clearSearchHistory()
        history = getSearchHistory()
    }

    func didSee(_ term: SearchTerm, in context: TrackingContext) {
        trackElementView(SearchTrackingPlan.recentSearchRow, about: SearchTrackingPlan.item(term), in: context)
    }

    func didSelect(_ term: SearchTerm, in context: TrackingContext) {
        trackElementInteraction(SearchTrackingPlan.recentSearchRow, about: SearchTrackingPlan.item(term), in: context)
    }

    func didSee(_ suggestion: Product, in context: TrackingContext) {
        trackElementView(SearchTrackingPlan.suggestionRow, about: TrackedProduct.item(suggestion), in: context)
    }

    func didSelect(_ suggestion: Product, in context: TrackingContext) {
        trackElementInteraction(SearchTrackingPlan.suggestionRow, about: TrackedProduct.item(suggestion), in: context)
    }
}
