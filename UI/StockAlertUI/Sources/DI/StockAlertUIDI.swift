public import SwiftUI
import Product
public import StockAlert
public import SnackbarUI
public import StockAlertUI
public import ProductActionsUIDI
public import Tracking
import TrackingUI

public struct StockAlertUIDI {
    private let navigation: StockAlertNavigation
    private let viewStockAlertProducts: ViewStockAlertProductsUseCase
    private let observeStockAlerts: ObserveStockAlertsUseCase
    private let setProductStockAlert: SetProductStockAlertUseCase
    private let snackbarPresenter: SnackbarPresenting
    private let productActionsUIDI: ProductActionsUIDI
    private let trackScreenView: TrackScreenViewUseCase
    private let trackElementView: TrackElementViewUseCase
    private let trackElementInteraction: TrackElementInteractionUseCase

    public init(
        navigation: StockAlertNavigation,
        viewStockAlertProducts: ViewStockAlertProductsUseCase,
        observeStockAlerts: ObserveStockAlertsUseCase,
        setProductStockAlert: SetProductStockAlertUseCase,
        snackbarPresenter: SnackbarPresenting,
        productActionsUIDI: ProductActionsUIDI,
        trackScreenView: TrackScreenViewUseCase,
        trackElementView: TrackElementViewUseCase,
        trackElementInteraction: TrackElementInteractionUseCase
    ) {
        self.navigation = navigation
        self.viewStockAlertProducts = viewStockAlertProducts
        self.observeStockAlerts = observeStockAlerts
        self.setProductStockAlert = setProductStockAlert
        self.snackbarPresenter = snackbarPresenter
        self.productActionsUIDI = productActionsUIDI
        self.trackScreenView = trackScreenView
        self.trackElementView = trackElementView
        self.trackElementInteraction = trackElementInteraction
    }

    @MainActor
    public func sectionView() -> some View {
        StockAlertSectionView(
            viewModel: viewModel(),
            accessory: removeButton,
            leadingAccessory: buyButton
        )
    }

    @MainActor
    public func allStockAlertsView() -> some View {
        StockAlertProductsListView(
            viewModel: viewModel(),
            emptyTitle: "No Stock Alerts",
            emptyIcon: "bell",
            emptyMessage: "Hit the bell on anything sold out and it waits here.",
            accessory: removeButton,
            leadingAccessory: buyButton
        )
        .trackingScreen(StockAlertTrackingPlan.screen)
    }

    @MainActor
    private func removeButton(product: Product) -> AnyView {
        AnyView(productActionsUIDI.removeStockAlertButton(product: product))
    }

    @MainActor
    private func buyButton(product: Product) -> AnyView {
        product.availability.isAvailable
            ? AnyView(productActionsUIDI.cardActionButton(product: product))
            : AnyView(EmptyView())
    }

    @MainActor
    private func viewModel() -> StockAlertProductsViewModel {
        StockAlertProductsViewModel(
            viewStockAlertProducts: viewStockAlertProducts,
            observeStockAlerts: observeStockAlerts,
            setProductStockAlert: setProductStockAlert,
            navigation: navigation,
            snackbarPresenter: snackbarPresenter,
            trackScreenView: trackScreenView,
            trackElementView: trackElementView,
            trackElementInteraction: trackElementInteraction
        )
    }
}
