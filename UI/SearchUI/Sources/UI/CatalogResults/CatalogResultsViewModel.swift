public import Foundation
public import Product
public import SnackbarUI
import ProductUI
public import Tracking

@MainActor
@Observable
public final class CatalogResultsViewModel {
    @ObservationIgnored public private(set) var inFlight: Task<Void, Never>?
    let filter: CatalogFilter
    private(set) var results: [Product] = []
    private(set) var isLoading = false
    private(set) var isLoadingMore = false

    private let browseCatalog: BrowseCatalogUseCase
    private let snackbarPresenter: SnackbarPresenting
    private let trackScreenView: TrackScreenViewUseCase
    private let trackElementView: TrackElementViewUseCase
    private let cardTracking: ProductCardTracking

    private let pageSize = 30
    private var page = 0
    private var hasMore = true
    private var isAsking = false

    public init(
        filter: CatalogFilter,
        browseCatalog: BrowseCatalogUseCase,
        snackbarPresenter: SnackbarPresenting,
        trackScreenView: TrackScreenViewUseCase,
        trackElementView: TrackElementViewUseCase,
        trackElementInteraction: TrackElementInteractionUseCase
    ) {
        self.filter = filter
        self.browseCatalog = browseCatalog
        self.snackbarPresenter = snackbarPresenter
        self.trackScreenView = trackScreenView
        self.trackElementView = trackElementView
        self.cardTracking = ProductCardTracking(trackElementView: trackElementView, trackElementInteraction: trackElementInteraction)
    }

    func didAppear(in context: TrackingContext) {
        trackScreenView(context.screen)
    }

    var list: TrackingContext.List { SearchTrackingPlan.results(filter, title: title) }

    func didSee(_ product: Product, in context: TrackingContext) {
        cardTracking.seen(product, in: context)
    }

    var title: String {
        switch filter {
        case .all: "All Products"
        case .search(let term): term.text
        case .category(let category): category.name
        }
    }

    var emptySearchText: String? {
        guard case .search(let term) = filter else { return nil }
        return term.text
    }

    func onAppear(in context: TrackingContext) async {
        guard results.isEmpty, !isAsking else { return }
        isLoading = true
        defer { isLoading = false }

        await load(reset: true, in: context)
    }

    func didLayOut(_ product: Product, in context: TrackingContext) {
        guard product.id == results.last?.id else { return }
        inFlight = Task { await loadMore(in: context) }
    }

    func loadMore(in context: TrackingContext) async {
        guard hasMore, !isAsking else { return }
        isLoadingMore = true
        defer { isLoadingMore = false }

        await load(reset: false, in: context)
    }

    private func load(reset: Bool, in context: TrackingContext) async {
        guard !isAsking else { return }
        isAsking = true
        defer { isAsking = false }

        let nextPage = reset ? 0 : page + 1

        switch await browseCatalog(matching: CatalogQuery(filter: filter, page: nextPage, pageSize: pageSize)) {
        case .success(let value):
            results = reset ? value : results + value
            page = nextPage
            hasMore = value.count == pageSize
        case .failure:
            let snackbar = Snackbar(
                title: "Nothing's Loading",
                message: "Check your signal and give it another go.",
                icon: "wifi.exclamationmark",
                action: .retry { [weak self] in
                    self?.inFlight = Task { await self?.load(reset: reset, in: context) }
                }
            )
            trackElementView(snackbar.trackingName, about: [], in: context)
            snackbarPresenter.show(snackbar)
        }
    }

    func didSelect(_ product: Product, in context: TrackingContext) {
        cardTracking.selected(product, in: context)
    }
}
