import Foundation
import SwiftUI
import AccountUI
import Product
import HomeUI
import SearchUI
import SearchUIDI
import WishlistUI
import WishlistUIDI
import BagUI
import OrderUIDI
import ProductActionsUI
import ProductUIDI
import SettingsUIDI
import StockAlertUI
import StockAlertUIDI

/// Martin, *Clean Architecture* (2017), Ch. 26 — The Main Component: every route in one place, in
/// the only layer that may know all the features. It also declares navigation policy — which
/// destinations require an account — so the rule sits beside the routes rather than in each screen.
public enum Destination: Hashable {
    case catalog(CatalogFilter)
    case productDetails(Product)
    case orderHistory
    case allFaves
    case allStockAlerts
    case settings

    var requiresAuthentication: Bool {
        switch self {
        /// A guest has real settings of their own — see `Component/Settings` — so there is nothing
        /// to gate here, unlike `orderHistory` and the two saved lists below.
        case .catalog, .productDetails, .settings:
            return false
        /// Everything a shopper keeps. Orders, faves and their stock alerts all belong
        /// to somebody, so there is nothing to show a guest — and the prompt happens here, where
        /// the policy already lives, rather than being remembered by each screen.
        case .orderHistory, .allFaves, .allStockAlerts:
            return true
        }
    }

    @ViewBuilder
    func makeView() -> some View {
        switch self {
        case .catalog(let filter):
            CompositionRoot.shared.presentation.search.catalogResultsView(filter: filter)
        case .productDetails(let product):
            CompositionRoot.shared.presentation.product.detailView(product: product)
        case .orderHistory:
            CompositionRoot.shared.presentation.order.historyView()
        case .allFaves:
            CompositionRoot.shared.presentation.wishlist.allFavesView()
        case .allStockAlerts:
            CompositionRoot.shared.presentation.stockAlert.allStockAlertsView()
        case .settings:
            CompositionRoot.shared.presentation.settings.mainView()
        }
    }
}

extension Navigator: HomeNavigation, SearchNavigation, WishlistNavigation, StockAlertNavigation,
                     BagNavigation, ProductActionsNavigation, AccountNavigation {
    func openOrderHistory(from screen: String) {
        open(.orderHistory, from: screen)
    }

    func openSettings() {
        open(.settings)
    }

    func openCatalog(filter: CatalogFilter) {
        open(.catalog(filter))
    }

    func openProductDetails(product: Product) {
        open(.productDetails(product))
    }

    func openAllFaves(from screen: String) {
        open(.allFaves, from: screen)
    }

    func openAllStockAlerts(from screen: String) {
        open(.allStockAlerts, from: screen)
    }

    func switchToBagTab() {
        bagPath = NavigationPath()
        selectedTab = .bag
    }
}
