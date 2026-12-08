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

@MainActor
final class User {
    private let sessions: MainBroadcast<Session>
    private let di: BagDI
    private let store: InMemoryBagStore

    let shop: FakeLookUpProductsUseCase

    private(set) var bag = Bag(items: [])

    private(set) var shown = Bag(items: []).checked(against: [], asked: [])

    convenience init() {
        self.init(keepingIn: InMemoryBagStore(keeping: [:]), session: .guest)
    }

    convenience init(signedInAs userId: Int) {
        self.init(keepingIn: InMemoryBagStore(keeping: [:]), session: Self.session(forUserId: userId))
    }

    convenience init(keptByAnOlderBuild json: String) throws {
        let kept = [BagKey(for: .guest).name: try StoredBag(data: Data(json.utf8)).bag]
        self.init(keepingIn: InMemoryBagStore(keeping: kept), session: .guest)
    }

    private init(keepingIn store: InMemoryBagStore, session: Session) {
        let shop = FakeLookUpProductsUseCase()
        self.shop = shop
        self.sessions = MainBroadcast(session)
        self.store = store
        self.di = BagDI(
            checkSession: StubCheckSessionUseCase(sessions: sessions),
            observeSession: SpyObserveSessionUseCase(sessions: sessions),
            lookUpProducts: shop,
            store: store
        )
    }

    func choose(productId: Int, atPrice price: Decimal) async {
        await seesTheBag()
        di.setBagItemUseCase(
            BagItem(
                productId: pid(productId),
                quantity: bag.quantity(of: pid(productId)) + 1,
                lastKnownPrice: usd(price),
                dateAdded: Date()
            )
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

    func opensTheApp() async -> User {
        await seesTheBag()
        return self
    }

    func leaveAndComeBack() async -> User {
        await User(keepingIn: store, session: sessions.value).opensTheApp()
    }

    private func seesTheBag() async {
        for await bag in di.observeBagUseCase() {
            self.bag = bag
            break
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

func shopSells(_ id: Int, at price: Decimal, remaining: Int) -> OnTheShelf {
    OnTheShelf(product: product(id, price: price, availability: .inStock(remaining: remaining)))
}

func shopHasSoldOutOf(_ id: Int, at price: Decimal) -> OnTheShelf {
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
