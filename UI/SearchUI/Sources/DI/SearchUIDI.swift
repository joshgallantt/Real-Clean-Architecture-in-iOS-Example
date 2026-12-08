public import SwiftUI
public import SearchUI
public import Product
public import SearchHistory
public import SnackbarUI
public import WishlistUIDI
public import ProductActionsUIDI
public import Tracking
import TrackingUI

public struct SearchUIDI {
    private let navigation: SearchNavigation
    private let browseCatalog: BrowseCatalogUseCase
    private let browseCategories: BrowseCategoriesUseCase
    private let viewSearchHistory: ViewSearchHistoryUseCase
    private let recordSearch: RecordSearchUseCase
    private let clearSearchHistory: ClearSearchHistoryUseCase
    private let snackbarPresenter: SnackbarPresenting
    private let wishlistUIDI: WishlistUIDI
    private let productActionsUIDI: ProductActionsUIDI
    private let trackScreenView: TrackScreenViewUseCase
    private let trackElementView: TrackElementViewUseCase
    private let trackElementInteraction: TrackElementInteractionUseCase
    private let trackEvent: TrackEventUseCase
    private let clock: any Clock<Duration>

    public init(
        navigation: SearchNavigation,
        browseCatalog: BrowseCatalogUseCase,
        browseCategories: BrowseCategoriesUseCase,
        viewSearchHistory: ViewSearchHistoryUseCase,
        recordSearch: RecordSearchUseCase,
        clearSearchHistory: ClearSearchHistoryUseCase,
        snackbarPresenter: SnackbarPresenting,
        wishlistUIDI: WishlistUIDI,
        productActionsUIDI: ProductActionsUIDI,
        trackScreenView: TrackScreenViewUseCase,
        trackElementView: TrackElementViewUseCase,
        trackElementInteraction: TrackElementInteractionUseCase,
        trackEvent: TrackEventUseCase,
        clock: any Clock<Duration>
    ) {
        self.navigation = navigation
        self.browseCatalog = browseCatalog
        self.browseCategories = browseCategories
        self.viewSearchHistory = viewSearchHistory
        self.recordSearch = recordSearch
        self.clearSearchHistory = clearSearchHistory
        self.snackbarPresenter = snackbarPresenter
        self.wishlistUIDI = wishlistUIDI
        self.productActionsUIDI = productActionsUIDI
        self.trackScreenView = trackScreenView
        self.trackElementView = trackElementView
        self.trackElementInteraction = trackElementInteraction
        self.trackEvent = trackEvent
        self.clock = clock
    }

    @MainActor
    public func mainView() -> some View {
        SearchTabScreenView(
            viewModel: SearchTabScreenViewModel(
                browseCategories: browseCategories,
                recordSearch: recordSearch,
                snackbarPresenter: snackbarPresenter,
                trackScreenView: trackScreenView,
                trackElementView: trackElementView,
                trackElementInteraction: trackElementInteraction,
                trackEvent: trackEvent
            ),
            searchingViewModel: SearchingViewModel(
                viewSearchHistory: viewSearchHistory,
                clearSearchHistory: clearSearchHistory,
                browseCatalog: browseCatalog,
                trackElementView: trackElementView,
                trackElementInteraction: trackElementInteraction,
                clock: clock
            ),
            navigation: navigation
        )
        .trackingScreen(SearchTrackingPlan.screen)
    }

    @MainActor
    public func catalogResultsView(filter: CatalogFilter) -> some View {
        CatalogResultsView(
            viewModel: CatalogResultsViewModel(
                filter: filter,
                browseCatalog: browseCatalog,
                snackbarPresenter: snackbarPresenter,
                trackScreenView: trackScreenView,
                trackElementView: trackElementView,
                trackElementInteraction: trackElementInteraction
            ),
            navigation: navigation,
            wishlistButton: { product in AnyView(wishlistUIDI.button(product: product)) },
            bagButton: { product in AnyView(productActionsUIDI.cardActionButton(product: product)) }
        )
        .trackingScreen(SearchTrackingPlan.resultsScreen)
    }
}
