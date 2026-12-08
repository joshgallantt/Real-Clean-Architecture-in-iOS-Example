import Broadcast
import Product
import ProductTestSupport
import Session
import SessionTestSupport
import Wishlist
import WishlistDI

@MainActor
final class User {
    private let sessions: MainBroadcast<Session>
    private let di: WishlistDI
    private let store: InMemoryWishlistStore
    private var heartsWatched: [ProductID] = []

    private(set) var wishlist = Wishlist()
    private(set) var heartIsFilled: [ProductID: Bool] = [:]

    convenience init() {
        self.init(keepingIn: InMemoryWishlistStore(on: .thatKeepsWhatItIsGiven), session: .guest)
    }

    convenience init(signedInAs userId: Int) {
        self.init(keepingIn: InMemoryWishlistStore(on: .thatKeepsWhatItIsGiven), session: Self.session(forUserId: userId))
    }

    convenience init(on device: Device) {
        self.init(keepingIn: InMemoryWishlistStore(on: device), session: .guest)
    }

    convenience init(on device: Device, signedInAs userId: Int) {
        self.init(keepingIn: InMemoryWishlistStore(on: device), session: Self.session(forUserId: userId))
    }

    private init(keepingIn store: InMemoryWishlistStore, session: Session) {
        self.sessions = MainBroadcast(session)
        self.store = store
        self.di = WishlistDI(
            getSession: StubGetSessionUseCase(sessions: sessions),
            observeSession: SpyObserveSessionUseCase(sessions: sessions),
            store: store
        )
    }

    @discardableResult
    func save(productId: Int) async -> Result<Void, WishlistError> {
        let outcome = await di.setProductIsWishlistedUseCase(productId: pid(productId), isWishlisted: true)
        await looks()
        return outcome
    }

    @discardableResult
    func unsave(productId: Int) async -> Result<Void, WishlistError> {
        let outcome = await di.setProductIsWishlistedUseCase(productId: pid(productId), isWishlisted: false)
        await looks()
        return outcome
    }

    func watchTheHeart(onProductId productId: Int) async {
        heartsWatched.append(pid(productId))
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

    func leaveAndComeBack() async -> User {
        let returning = User(keepingIn: store, session: sessions.value)
        await returning.looks()
        return returning
    }

    private func looks() async {
        for await wishlist in di.observeWishlistUseCase() {
            self.wishlist = wishlist
            break
        }
        for productId in heartsWatched {
            for await isFilled in di.observeProductIsWishlistedUseCase(productId: productId) {
                heartIsFilled[productId] = isFilled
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
