public import Foundation
public import Product
public import SearchHistory
public import Tracking
import TrackingUI

@MainActor
@Observable
public final class SearchingViewModel {
    @ObservationIgnored public private(set) var inFlight: Task<Void, Never>?
    private(set) var history = SearchHistory(terms: [])
    private(set) var suggestions: [Product] = []
    private(set) var isSuggesting: Bool = false

    private let viewSearchHistory: ViewSearchHistoryUseCase
    private let clearSearchHistory: ClearSearchHistoryUseCase
    private let browseCatalog: BrowseCatalogUseCase
    private let trackElementView: TrackElementViewUseCase
    private let trackElementInteraction: TrackElementInteractionUseCase
    private let clock: any Clock<Duration>
    private let pauseBeforeSuggesting: Duration = .milliseconds(300)
    private var latestQuery = 0

    public init(
        viewSearchHistory: ViewSearchHistoryUseCase,
        clearSearchHistory: ClearSearchHistoryUseCase,
        browseCatalog: BrowseCatalogUseCase,
        trackElementView: TrackElementViewUseCase,
        trackElementInteraction: TrackElementInteractionUseCase,
        clock: any Clock<Duration>
    ) {
        self.viewSearchHistory = viewSearchHistory
        self.clearSearchHistory = clearSearchHistory
        self.browseCatalog = browseCatalog
        self.trackElementView = trackElementView
        self.trackElementInteraction = trackElementInteraction
        self.clock = clock
    }

    func onAppear() async {
        history = viewSearchHistory()
    }

    func queryChanged(_ typed: String) {
        inFlight?.cancel()
        latestQuery += 1
        let query = latestQuery

        guard let term = SearchTerm(typed) else {
            suggestions = []
            isSuggesting = false
            return
        }

        inFlight = Task {
            try? await clock.sleep(for: pauseBeforeSuggesting)
            guard query == latestQuery else { return }

            isSuggesting = true
            let answer = await browseCatalog(matching: .search(term, page: 0, pageSize: 10))
            guard query == latestQuery else { return }

            isSuggesting = false
            if case .success(let products) = answer {
                suggestions = products
            }
        }
    }

    func clearHistory(in context: TrackingContext) {
        trackElementInteraction(SearchTrackingPlan.clearHistory, about: [], in: context)
        clearSearchHistory()
        history = viewSearchHistory()
    }

    func didSee(_ term: SearchTerm, in context: TrackingContext) {
        trackElementView(SearchTrackingPlan.recentSearchRow, about: [SearchTrackingPlan.item(term)], in: context)
    }

    func didSelect(_ term: SearchTerm, in context: TrackingContext) {
        trackElementInteraction(SearchTrackingPlan.recentSearchRow, about: [SearchTrackingPlan.item(term)], in: context)
    }

    func didSee(_ suggestion: Product, in context: TrackingContext) {
        trackElementView(SearchTrackingPlan.suggestionRow, about: [TrackedProduct.item(suggestion)], in: context)
    }

    func didSelect(_ suggestion: Product, in context: TrackingContext) {
        trackElementInteraction(SearchTrackingPlan.suggestionRow, about: [TrackedProduct.item(suggestion)], in: context)
    }
}
