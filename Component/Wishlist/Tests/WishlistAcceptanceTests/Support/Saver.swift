import Broadcast
import Foundation
import Product
import ProductTestSupport
import Session
import SessionTestSupport
import Wishlist
import WishlistData
import WishlistDI

@MainActor
final class Saver {
    private let directory: URL
    private let sessions: MainBroadcast<Session>
    private let di: WishlistDI
    private let store: FakeHeldWishlistStore
    private var heartsWatched: [ProductID] = []

    private(set) var wishlist = Wishlist()
    private(set) var heartIsFilled: [ProductID: Bool] = [:]

    init(in directory: URL = .newTemporaryDirectory, signedInAs userId: Int? = nil) {
        self.directory = directory
        self.sessions = MainBroadcast(Self.session(forUserId: userId))
        let store = FakeHeldWishlistStore(
            over: FileWishlistStore(
                directory: directory,
                legacyDefaults: UserDefaults(suiteName: UUID().uuidString)!
            )
        )
        self.store = store
        self.di = WishlistDI(
            getSession: StubGetSessionUseCase(sessions: sessions),
            observeSession: SpyObserveSessionUseCase(sessions: sessions),
            store: store
        )
    }

    func startsSavingWhileTheDiskIsSlow(productId: Int) async -> Task<Void, Never> {
        await store.holdWrites()
        let saving = Task {
            _ = await di.setProductIsWishlistedUseCase(productId: pid(productId), isWishlisted: true)
        }
        await store.untilAWriteIsHeld()
        return saving
    }

    func theDiskFinishes(_ saving: Task<Void, Never>) async {
        await store.letWritesThrough()
        await saving.value
        await looks()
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

    func leaveAndComeBack() async -> Saver {
        let returning = Saver(in: directory, signedInAs: signedInUserId)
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
        return file.appending(path: "wishlist", directoryHint: .isDirectory)
    }
}

extension Result where Success == Void, Failure: Equatable {
    var failure: Failure? { if case .failure(let error) = self { error } else { nil } }
}
