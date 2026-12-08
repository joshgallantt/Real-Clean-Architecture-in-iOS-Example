import Broadcast
import Foundation
import Product
import ProductTestSupport
import Session
import SessionTestSupport
import StockAlert
import StockAlertData
import StockAlertDI

@MainActor
final class Shopper {
    private let directory: URL
    private let legacyDirectory: URL
    private let sessions: MainBroadcast<Session>
    private let di: StockAlertDI
    private let store: FakeHeldStockAlertStore
    private var bellsWatched: [ProductID] = []

    private(set) var stockAlerts = StockAlerts()
    private(set) var bellIsOn: [ProductID: Bool] = [:]

    let shop = FakeLookUpProductsUseCase()

    init(
        in directory: URL = .newTemporaryDirectory,
        legacyDirectory: URL = .newTemporaryDirectory,
        signedInAs userId: Int? = nil
    ) {
        self.directory = directory
        self.legacyDirectory = legacyDirectory
        self.sessions = MainBroadcast(Self.session(forUserId: userId))
        let store = FakeHeldStockAlertStore(
            over: FileStockAlertStore(directory: directory, legacyDirectory: legacyDirectory)
        )
        self.store = store
        self.di = StockAlertDI(
            getSession: StubGetSessionUseCase(sessions: sessions),
            observeSession: SpyObserveSessionUseCase(sessions: sessions),
            lookUpProducts: shop,
            store: store
        )
    }

    func startsSettingAnAlertWhileTheDiskIsSlow(productId: Int) async -> Task<Void, Never> {
        await store.holdWrites()
        let setting = Task {
            _ = await di.setProductStockAlertUseCase(productId: pid(productId), isOn: true)
        }
        await store.untilAWriteIsHeld()
        return setting
    }

    func theDiskFinishes(_ setting: Task<Void, Never>) async {
        await store.letWritesThrough()
        await setting.value
        await looks()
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

    func opensTheApp() async -> Shopper {
        await looks()
        return self
    }

    func leaveAndComeBack() async -> Shopper {
        await Shopper(in: directory, legacyDirectory: legacyDirectory, signedInAs: signedInUserId).opensTheApp()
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

    private var signedInUserId: Int? {
        if case .authenticated(let user) = sessions.value { return user.id.rawValue }
        return nil
    }

    private static func session(forUserId userId: Int?) -> Session {
        guard let userId else { return .guest }
        return .authenticated(
            User(
                id: UserID(rawValue: userId),
                email: Email("shopper@example.com"),
                name: PersonName(first: "Ada", last: nil)
            )
        )
    }
}

extension URL {
    static var newTemporaryDirectory: URL {
        FileManager.default.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
    }

    static func unwritableDirectory() throws -> URL {
        let file = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try Data("not a directory".utf8).write(to: file)
        return file.appending(path: "alerts", directoryHint: .isDirectory)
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
