public import Foundation
public import Home
import Product
import ProductUI
public import Tracking

@MainActor
@Observable
public final class HomeScreenViewModel {
    @ObservationIgnored public private(set) var inFlight: Task<Void, Never>?
    private(set) var state: HomeScreenState = .loading

    private let drawHomeFeed: DrawHomeFeedUseCase
    private let navigation: HomeNavigation
    private let trackScreenView: TrackScreenViewUseCase
    private let trackElementInteraction: TrackElementInteractionUseCase
    private let cardTracking: ProductCardTracking
    private var isDrawing = false

    public init(
        drawHomeFeed: DrawHomeFeedUseCase,
        navigation: HomeNavigation,
        trackScreenView: TrackScreenViewUseCase,
        trackElementView: TrackElementViewUseCase,
        trackElementInteraction: TrackElementInteractionUseCase
    ) {
        self.drawHomeFeed = drawHomeFeed
        self.navigation = navigation
        self.trackScreenView = trackScreenView
        self.trackElementInteraction = trackElementInteraction
        self.cardTracking = ProductCardTracking(trackElementView: trackElementView, trackElementInteraction: trackElementInteraction)
    }

    func didAppear(in context: TrackingContext) {
        trackScreenView(context.screen)
    }

    func onAppear() async {
        if case .loaded = state { return }
        await load()
    }

    func didTapRetry(in context: TrackingContext) {
        guard !isDrawing else { return }
        trackElementInteraction(HomeTrackingPlan.retry, about: [], in: context)
        inFlight = Task { await load() }
    }

    private func load() async {
        guard !isDrawing else { return }
        isDrawing = true
        defer { isDrawing = false }

        switch await drawHomeFeed() {
        case .success(let feed):
            state = .loaded(feed)
        case .failure:
            state = .error
        }
    }

    func didSelect(_ product: Product, in context: TrackingContext) {
        cardTracking.selected(product, in: context)
        navigation.openProductDetails(product: product)
    }

    func didSee(_ product: Product, in context: TrackingContext) {
        cardTracking.seen(product, in: context)
    }

    func didTapViewAll(for carousel: HomeCarousel, in context: TrackingContext) {
        trackElementInteraction(HomeTrackingPlan.viewAll, about: [HomeTrackingPlan.item(carousel.category)], in: context)
        navigation.openCatalog(filter: .category(carousel.category))
    }
}
