import Foundation
import BagDI
import HomeDI
import OrderDI
import SearchHistoryDI
import SessionDI
import SettingsDI
import TrackingDI
import StockAlertDI
import WishlistDI

@MainActor
struct DomainAssembler {
    let session: SessionDI
    let catalog: Catalog
    let home: HomeDI
    let searchHistory: SearchHistoryDI
    let wishlist: WishlistDI
    let bag: BagDI
    let settings: SettingsDI
    let stockAlerts: StockAlertDI
    let orders: OrderDI
    let tracking: TrackingDI

    init(data: DataAssembler, catalog: Catalog) {
        self.catalog = catalog

        home = HomeDI(
            browseCatalog: catalog.browseCatalog,
            browseCategories: catalog.browseCategories
        )

        tracking = TrackingDI(
            firebase: data.firebaseClient,
            mParticle: data.mParticleClient,
            logger: data.trackingLogger,
            consent: data.trackingConsent
        )

        let session = SessionDI(
            sessionStore: data.sessionStore,
            authClient: data.authClient
        )
        self.session = session

        searchHistory = SearchHistoryDI(
            store: data.searchHistoryStore,
            getSession: session.getSessionUseCase
        )
        wishlist = WishlistDI(
            getSession: session.getSessionUseCase,
            observeSession: session.observeSessionUseCase,
            store: data.wishlistStore
        )
        bag = BagDI(
            getSession: session.getSessionUseCase,
            observeSession: session.observeSessionUseCase,
            lookUpProducts: catalog.lookUpProducts,
            store: data.bagStore,
            retryWritesAfter: data.retryWritesAfter,
            clock: data.clock
        )
        settings = SettingsDI(
            getSession: session.getSessionUseCase,
            observeSession: session.observeSessionUseCase,
            store: data.settingsStore
        )
        stockAlerts = StockAlertDI(
            getSession: session.getSessionUseCase,
            observeSession: session.observeSessionUseCase,
            lookUpProducts: catalog.lookUpProducts,
            store: data.stockAlertStore
        )
        orders = OrderDI(
            getSession: session.getSessionUseCase,
            observeSession: session.observeSessionUseCase,
            store: data.orderStore,
            payment: data.paymentClient,
            retryWritesAfter: data.retryWritesAfter,
            clock: data.clock
        )
    }
}
