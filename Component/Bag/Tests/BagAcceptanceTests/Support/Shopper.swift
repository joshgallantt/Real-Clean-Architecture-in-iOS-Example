import MoneyTestSupport
import Broadcast
import Foundation
import Bag
import BagData
import BagDI
import Money
import Product
import ProductTestSupport
import Session
import SessionTestSupport
import TestClock

@MainActor
final class Shopper {
    private let directory: URL
    private let sessions: MainBroadcast<Session>
    private let di: BagDI
    private let store: FakeReluctantBagStore
    private let clock = TestClock()
    private let retryWait: Duration
    private var retriesToWaitFor: Int

    let shop = FakeLookUpProductsUseCase()

    private(set) var bag = Bag()

    private(set) var shown = Bag().checked(against: [], asked: [])

    init(
        in directory: URL = .newTemporaryDirectory,
        signedInAs userId: Int? = nil,
        theDiskRefusesTheFirst refusals: Int = 0
    ) {
        self.directory = directory
        let retryWait: Duration = .seconds(1)
        self.retryWait = retryWait
        self.retriesToWaitFor = refusals
        self.sessions = MainBroadcast(Self.session(forUserId: userId))
        let store = FakeReluctantBagStore(refusing: refusals, over: FileBagStore(directory: directory))
        self.store = store
        self.di = BagDI(
            getSession: StubGetSessionUseCase(sessions: sessions),
            observeSession: SpyObserveSessionUseCase(sessions: sessions),
            lookUpProducts: shop,
            store: store,
            retryWritesAfter: [retryWait, retryWait],
            clock: clock
        )
    }

    func choose(productId: Int, atPrice price: Decimal) async {
        await seesTheBag()
        di.setBagItemUseCase(
            BagItem(productId: pid(productId), quantity: bag.quantity(of: pid(productId)) + 1, lastKnownPrice: usd(price))
        )
        await seesTheBag()
    }

    func changeQuantity(ofProductId productId: Int, to quantity: Int) async {
        await set(productId, to: quantity)
    }

    func remove(productId: Int) async {
        await set(productId, to: 0)
    }

    private func set(_ productId: Int, to quantity: Int) async {
        await seesTheBag()
        guard let line = bag.items.first(where: { $0.productId == pid(productId) }) else { return }
        di.setBagItemUseCase(line.withQuantity(quantity))
        await seesTheBag()
    }

    func signIn(asUserId userId: Int) async {
        sessions.send(Self.session(forUserId: userId))
        await seesTheBag()
    }

    func signOut() async {
        sessions.send(.guest)
        await seesTheBag()
    }

    func theShopNowSells(_ products: OnTheShelf...) {
        shop.stock = products
    }

    func looks() async {
        shown = await di.checkBagUseCase()
        await seesTheBag()
    }

    func looksWhileTheShopCannotBeReached() async {
        shop.cannotBeReached = true
        await looks()
        shop.cannotBeReached = false
    }

    func leaves() async {
        for line in bag.lines(toBecome: shown.bag) {
            di.setBagItemUseCase(line)
        }
        await seesTheBag()
    }

    func visits() async {
        await looks()
        await leaves()
    }

    func opensTheApp() async -> Shopper {
        await seesTheBag()
        return self
    }

    func leaveAndComeBack() async -> Shopper {
        await writesToSettle()
        return await Shopper(in: directory, signedInAs: signedInUserId).opensTheApp()
    }

    func writesToSettle() async {
        while retriesToWaitFor > 0 {
            await clock.sleepBegins()
            await clock.advance(by: retryWait)
            retriesToWaitFor -= 1
        }
        await store.untilKept(bag, for: sessions.value)
    }

    private func seesTheBag() async {
        for await bag in di.observeBagUseCase() {
            self.bag = bag
            break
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
}

func shopSells(_ id: Int, at price: Decimal, remaining: Int = 10) -> OnTheShelf {
    OnTheShelf(product: product(id, price: price, availability: .inStock(remaining: remaining)))
}

func shopHasSoldOutOf(_ id: Int, at price: Decimal = 1) -> OnTheShelf {
    OnTheShelf(product: product(id, price: price, availability: .outOfStock))
}

private func product(_ id: Int, price: Decimal, availability: Availability) -> Product {
    Product(
        id: pid(id),
        title: "Product \(id)",
        description: "",
        category: CategoryID(rawValue: "beauty"),
        price: usd(price),
        rating: 4.5,
        availability: availability,
        brand: "Acme",
        thumbnail: "https://cdn.example.com/\(id).png",
        images: []
    )
}

func aDiskThatCannotBeWrittenToSaysSo() async -> Bool {
    let blocked = URL.newTemporaryDirectory
    guard (try? Data().write(to: blocked)) != nil else { return false }
    do {
        try await FileBagStore(directory: blocked).setBag(Bag(), for: .guest)
        return false
    } catch {
        return true
    }
}
