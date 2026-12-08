public import Foundation
public import Product
public import SnackbarUI
public import Wishlist
import ProductUI
public import Tracking

@MainActor
@Observable
public final class SavedProductsViewModel {
    @ObservationIgnored private var hydrationTask: Task<Void, Never>?
    @ObservationIgnored private var following: [Task<Void, Never>] = []
    @ObservationIgnored public private(set) var inFlight: Task<Void, Never>?
    private(set) var products: [Product] = []
    private(set) var isLoading = false
    private(set) var isLoadingMore = false

    private let pageSize: Int
    private let observeWishlist: ObserveWishlistUseCase
    private let lookUpProducts: LookUpProductsUseCase
    private let setProductIsWishlisted: SetProductIsWishlistedUseCase
    private let navigation: WishlistNavigation
    private let snackbarPresenter: SnackbarPresenting
    private let trackScreenView: TrackScreenViewUseCase
    private let trackElementView: TrackElementViewUseCase
    private let trackElementInteraction: TrackElementInteractionUseCase
    private let cardTracking: ProductCardTracking

    private var saved: [ProductID] = []
    private var cache: [ProductID: Product] = [:]
    private var loadedCount: Int
    @ObservationIgnored private var isClearing = false

    public init(
        observeWishlist: ObserveWishlistUseCase,
        lookUpProducts: LookUpProductsUseCase,
        setProductIsWishlisted: SetProductIsWishlistedUseCase,
        navigation: WishlistNavigation,
        snackbarPresenter: SnackbarPresenting,
        trackScreenView: TrackScreenViewUseCase,
        trackElementView: TrackElementViewUseCase,
        trackElementInteraction: TrackElementInteractionUseCase,
        pageSize: Int
    ) {
        self.observeWishlist = observeWishlist
        self.lookUpProducts = lookUpProducts
        self.setProductIsWishlisted = setProductIsWishlisted
        self.navigation = navigation
        self.snackbarPresenter = snackbarPresenter
        self.trackScreenView = trackScreenView
        self.trackElementView = trackElementView
        self.trackElementInteraction = trackElementInteraction
        self.cardTracking = ProductCardTracking(trackElementView: trackElementView, trackElementInteraction: trackElementInteraction)
        self.pageSize = pageSize
        self.loadedCount = pageSize
    }

    deinit {
        for task in following {
            task.cancel()
        }
    }

    var isEmpty: Bool { products.isEmpty }

    var savedCount: Int { saved.count }

    func didConfirmClear(in context: TrackingContext) {
        let losing = products.map(\.id)
        guard !losing.isEmpty, !isClearing else { return }
        isClearing = true
        trackElementInteraction(WishlistTrackingPlan.clear, about: [WishlistTrackingPlan.item(WishlistTrackingPlan.faves)], in: context)
        inFlight = Task { [weak self, setProductIsWishlisted] in
            for productId in losing {
                await setProductIsWishlisted(productId: productId, isWishlisted: false)
            }
            self?.isClearing = false
        }
    }

    func didAppear(in context: TrackingContext) {
        trackScreenView(context.screen)
    }

    func didSee(_ product: Product, in context: TrackingContext) {
        cardTracking.seen(product, in: context)
    }

    func didSelect(_ product: Product, in context: TrackingContext) {
        cardTracking.selected(product, in: context)
        navigation.openProductDetails(product: product)
    }

    private func show(_ snackbar: Snackbar, in context: TrackingContext) {
        trackElementView(snackbar.trackingName, about: [], in: context)
        snackbarPresenter.show(snackbar)
    }

    func onAppear(in context: TrackingContext) {
        guard following.isEmpty else { return }

        let wishlists = observeWishlist()
        following.append(Task { [weak self] in
            for await wishlist in wishlists {
                await self?.savedChanged(wishlist.items.map(\.productId), in: context)
            }
        })
    }

    func didLayOut(_ product: Product, in context: TrackingContext) {
        guard product.id == products.last?.id else { return }
        loadNextPage(in: context)
    }

    private func loadNextPage(in context: TrackingContext) {
        guard loadedCount < saved.count, !isLoading, !isLoadingMore else { return }
        loadedCount += pageSize
        hydrate(isPaging: true, in: context)
    }

    private func savedChanged(_ ids: [ProductID], in context: TrackingContext) async {
        saved = ids

        let held = Set(ids)
        cache = cache.filter { held.contains($0.key) }

        hydrate(isPaging: false, in: context)
        await hydrationTask?.value
    }

    private func hydrate(isPaging: Bool, in context: TrackingContext) {
        hydrationTask?.cancel()

        let window = Array(saved.prefix(loadedCount))
        let missing = window.filter { cache[$0] == nil }

        guard !missing.isEmpty else {
            isLoading = false
            isLoadingMore = false
            products = showing(window)
            return
        }

        if isPaging {
            isLoadingMore = true
        } else {
            isLoading = true
        }

        let task = Task { [weak self] in
            guard let self else { return }
            let result = await self.lookUpProducts(ids: missing)
            guard !Task.isCancelled else { return }

            switch result {
            case .success(let fetched):
                for product in fetched {
                    self.cache[product.id] = product
                }

            case .failure:
                self.show(Snackbar(
                    title: "Faves Won't Load",
                    message: "Check your signal and give it another go.",
                    icon: "wifi.exclamationmark",
                    action: .retry { [weak self] in self?.hydrate(isPaging: isPaging, in: context) }
                ), in: context)
            }

            self.products = self.showing(window)
            self.isLoading = false
            self.isLoadingMore = false
        }
        hydrationTask = task
        inFlight = task
    }

    private func showing(_ window: [ProductID]) -> [Product] {
        window.compactMap { cache[$0] }
    }
}
