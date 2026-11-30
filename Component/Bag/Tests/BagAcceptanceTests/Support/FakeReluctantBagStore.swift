import Bag
import BagData
import Session
import Synchronization

final class FakeReluctantBagStore: BagStore {
    struct Refused: Error {}

    private let refusalsLeft: Mutex<Int>
    private let store: BagStore

    init(refusing refusals: Int, over store: BagStore) {
        self.refusalsLeft = Mutex(refusals)
        self.store = store
    }

    func getBag(for session: Session) -> Bag {
        store.getBag(for: session)
    }

    func setBag(_ bag: Bag, for session: Session) async throws {
        let refuses = refusalsLeft.withLock { left in
            defer { left = max(0, left - 1) }
            return left > 0
        }
        if refuses { throw Refused() }
        try await store.setBag(bag, for: session)
    }
}
