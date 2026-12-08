import Foundation
import BagData
import SearchHistoryData
import SessionData
import Order
import OrderData
import SettingsData
import TrackingData
import StockAlertData
import WishlistData

@MainActor
struct DataAssembler {
    let clock: any Clock<Duration>
    let sessionStore: SessionStore
    let authClient: AuthClient
    let searchHistoryStore: SearchHistoryStore
    let wishlistStore: WishlistStore
    let bagStore: BagStore
    let settingsStore: SettingsStore
    let stockAlertStore: StockAlertStore
    let orderStore: OrderStore

    let paymentClient: PaymentService

    let retryWritesAfter: [Duration]

    let firebaseClient: FirebaseClient
    let mParticleClient: MParticleClient
    let trackingLogger: LoggerClient

    let trackingConsent: TrackingConsentSource

    static let trackingSubsystem = "io.flixly.iPhone"

    static let signInLasts: TimeInterval = 60 * 60 * 24 * 7

    init() {
        let clock = ContinuousClock()
        self.clock = clock
        sessionStore = DefaultSessionStore(vault: KeychainSessionVault(service: "io.flixly.iPhone"), clock: clock)
        authClient = FakeAuthClient(userStore: UserDefaultsUserStore(), tokenLifetime: Self.signInLasts)
        searchHistoryStore = UserDefaultsSearchHistoryStore()
        wishlistStore = FileWishlistStore(
            directory: FileWishlistStore.defaultDirectory,
            legacy: UserDefaultsLegacyWishlistStore()
        )
        bagStore = FileBagStore()
        settingsStore = FileSettingsStore()
        stockAlertStore = FileStockAlertStore()
        orderStore = FileOrderStore()
        paymentClient = FakePaymentService()
        retryWritesAfter = [.milliseconds(200), .seconds(1)]
        firebaseClient = NoOpFirebaseClient()
        mParticleClient = NoOpMParticleClient()
        trackingLogger = OSLogLoggerClient(subsystem: Self.trackingSubsystem, category: "Tracking")
        trackingConsent = AppTrackingTransparencyConsentSource()
    }
}
