import Broadcast
import Product
import ProductTestSupport
import Session
import SessionTestSupport
import StockAlert
import StockAlertDI

@MainActor
final class User {
    private let sessions: MainBroadcast<Session>
    private let di: StockAlertDI
    private let store: InMemoryStockAlertStore
    private var bellsWatched: [ProductID] = []

    private(set) var stockAlerts = StockAlerts()
    private(set) var bellIsOn: [ProductID: Bool] = [:]

    let shop: FakeLookUpProductsUseCase

    convenience init() {
        self.init(keepingIn: InMemoryStockAlertStore(on: .thatKeepsWhatItIsGiven), session: .guest)
    }

    convenience init(signedInAs userId: Int) {
        self.init(
            keepingIn: InMemoryStockAlertStore(on: .thatKeepsWhatItIsGiven),
            session: Self.session(forUserId: userId)
        )
    }

    convenience init(on device: Device) {
        self.init(keepingIn: InMemoryStockAlertStore(on: device), session: .guest)
    }

    convenience init(on device: Device, signedInAs userId: Int) {
        self.init(keepingIn: InMemoryStockAlertStore(on: device), session: Self.session(forUserId: userId))
    }

    private init(keepingIn store: InMemoryStockAlertStore, session: Session) {
        let shop = FakeLookUpProductsUseCase()
        self.shop = shop
        self.sessions = MainBroadcast(session)
        self.store = store
        self.di = StockAlertDI(
            getSession: StubGetSessionUseCase(sessions: sessions),
            observeSession: SpyObserveSessionUseCase(sessions: sessions),
            lookUpProducts: shop,
            store: store
        )
    }

    func theShopSells(_ shelf: OnTheShelf...) {
        shop.stock = shelf
    }

    func alertedProducts() async -> Result<[Product], StockAlertError> {
        await di.getStockAlertProductsUseCase()
    }

    func shown() async -> [ProductID] {
        await shownProducts().map(\.id)
    }

    func shownAsSoldOut() async -> [ProductID] {
        await shownProducts().filter { !$0.availability.isAvailable }.map(\.id)
    }

    func shownAsBack() async -> [ProductID] {
        await shownProducts().filter(\.availability.isAvailable).map(\.id)
    }

    private func shownProducts() async -> [Product] {
        guard case .success(let products) = await alertedProducts() else { return [] }
        return products
    }

    @discardableResult
    func setAlert(productId: Int) async -> Result<Void, StockAlertError> {
        let outcome = await di.setProductStockAlertUseCase(productId: pid(productId), isOn: true)
        await looks()
        return outcome
    }

    @discardableResult
    func clearAlert(productId: Int) async -> Result<Void, StockAlertError> {
        let outcome = await di.setProductStockAlertUseCase(productId: pid(productId), isOn: false)
        await looks()
        return outcome
    }

    func watchTheBell(onProductId productId: Int) async {
        bellsWatched.append(pid(productId))
        await looks()
    }

    func signIn(asUserId userId: Int) async {
        sessions.send(Self.session(forUserId: userId))
        await looks()
    }

    func signOut() async {
        sessions.send(.guest)
        await looks()
    }

    func opensTheApp() async -> User {
        await looks()
        return self
    }

    func leaveAndComeBack() async -> User {
        await User(keepingIn: store, session: sessions.value).opensTheApp()
    }

    private func looks() async {
        for await stockAlerts in di.observeStockAlertsUseCase() {
            self.stockAlerts = stockAlerts
            break
        }
        for productId in bellsWatched {
            for await isOn in di.observeProductHasStockAlertUseCase(productId: productId) {
                bellIsOn[productId] = isOn
                break
            }
        }
    }

    private static func session(forUserId userId: Int) -> Session {
        .authenticated(
            .init(
                id: UserID(rawValue: userId),
                email: Email("shopper@example.com"),
                name: PersonName(first: "Ada", last: nil)
            )
        )
    }
}

extension Result where Success == Void, Failure: Equatable {
    var failure: Failure? { if case .failure(let error) = self { error } else { nil } }
}

func inStock(_ id: Int) -> OnTheShelf {
    OnTheShelf(product: .fixture(id: id, availability: .inStock(remaining: 5)))
}

func soldOut(_ id: Int) -> OnTheShelf {
    OnTheShelf(product: .fixture(id: id, availability: .outOfStock))
}
