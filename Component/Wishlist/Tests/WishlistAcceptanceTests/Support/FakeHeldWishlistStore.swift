import Session
import Wishlist
import WishlistData

actor FakeHeldWishlistStore: WishlistStore {
    private let store: WishlistStore
    private var isHolding = false
    private var held: [CheckedContinuation<Void, Never>] = []
    private var waitingForAHeldWrite: [CheckedContinuation<Void, Never>] = []

    init(over store: WishlistStore) {
        self.store = store
    }

    nonisolated func getItems(for owner: UserID?) -> [WishlistItem] {
        store.getItems(for: owner)
    }

    func setItems(_ items: [WishlistItem], for owner: UserID?) async throws {
        if isHolding {
            await withCheckedContinuation { write in
                held.append(write)
                waitingForAHeldWrite.forEach { $0.resume() }
                waitingForAHeldWrite = []
            }
        }
        try await store.setItems(items, for: owner)
    }

    func holdWrites() {
        isHolding = true
    }

    func untilAWriteIsHeld() async {
        guard held.isEmpty else { return }
        await withCheckedContinuation { waitingForAHeldWrite.append($0) }
    }

    func letWritesThrough() {
        isHolding = false
        held.forEach { $0.resume() }
        held = []
    }
}
