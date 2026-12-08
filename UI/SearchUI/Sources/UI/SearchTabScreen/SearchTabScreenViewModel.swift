public import Foundation
public import Product
public import SearchHistory
public import SnackbarUI
public import Tracking

@MainActor
@Observable
public final class SearchTabScreenViewModel {
    @ObservationIgnored public private(set) var inFlight: Task<Void, Never>?
    var query: String = ""
    var isSearchActive: Bool = false
    private(set) var categories: [ProductCategory] = []

    private let browseCategories: BrowseCategoriesUseCase
    private let recordSearch: RecordSearchUseCase
    private let snackbarPresenter: SnackbarPresenting
    private let trackScreenView: TrackScreenViewUseCase
    private let trackElementView: TrackElementViewUseCase
    private let trackElementInteraction: TrackElementInteractionUseCase
    private let trackEvent: TrackEventUseCase
    private var isAskingForCategories = false

    public init(
        browseCategories: BrowseCategoriesUseCase,
        recordSearch: RecordSearchUseCase,
        snackbarPresenter: SnackbarPresenting,
        trackScreenView: TrackScreenViewUseCase,
        trackElementView: TrackElementViewUseCase,
        trackElementInteraction: TrackElementInteractionUseCase,
        trackEvent: TrackEventUseCase
    ) {
        self.browseCategories = browseCategories
        self.recordSearch = recordSearch
        self.snackbarPresenter = snackbarPresenter
        self.trackScreenView = trackScreenView
        self.trackElementView = trackElementView
        self.trackElementInteraction = trackElementInteraction
        self.trackEvent = trackEvent
    }

    func didAppear(in context: TrackingContext) {
        trackScreenView(context.screen)
    }

    func onAppear(in context: TrackingContext) async {
        guard categories.isEmpty else { return }
        await loadCategories(in: context)
    }

    private func loadCategories(in context: TrackingContext) async {
        guard !isAskingForCategories else { return }
        isAskingForCategories = true
        defer { isAskingForCategories = false }

        switch await browseCategories() {
        case .success(let value):
            categories = value
        case .failure:
            show(Snackbar(
                title: "Nothing's Loading",
                message: "Check your signal and give it another go.",
                icon: "wifi.exclamationmark",
                action: .retry { [weak self] in
                    self?.inFlight = Task { await self?.loadCategories(in: context) }
                }
            ), in: context)
        }
    }

    func didSubmitSearch(_ term: SearchTerm, in context: TrackingContext) {
        recordSearch(term)
        trackEvent(TrackingEvent(name: .productsSearched, context: context, items: [], properties: ["query": term.text]))
    }

    func didSeeAllProducts(in context: TrackingContext) {
        trackElementView(SearchTrackingPlan.categoryRow, about: [SearchTrackingPlan.allProducts], in: context)
    }

    func didSelectAllProducts(in context: TrackingContext) {
        trackElementInteraction(SearchTrackingPlan.categoryRow, about: [SearchTrackingPlan.allProducts], in: context)
    }

    func didSee(_ category: ProductCategory, in context: TrackingContext) {
        trackElementView(SearchTrackingPlan.categoryRow, about: [SearchTrackingPlan.item(category)], in: context)
    }

    func didSelectCategory(_ category: ProductCategory, in context: TrackingContext) {
        trackElementInteraction(SearchTrackingPlan.categoryRow, about: [SearchTrackingPlan.item(category)], in: context)
    }

    private func show(_ snackbar: Snackbar, in context: TrackingContext) {
        trackElementView(snackbar.trackingName, about: [], in: context)
        snackbarPresenter.show(snackbar)
    }
}
