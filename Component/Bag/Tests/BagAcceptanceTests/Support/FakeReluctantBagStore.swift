import Bag
import BagData
import Session

actor FakeReluctantBagStore: BagStore {
    struct Refused: Error {}

    private struct Waiter {
        let owner: Int?
        let bag: Bag
        let kept: CheckedContinuation<Void, Never>
    }

    private var refusalsLeft: Int
    private var kept: [Int?: Bag] = [:]
    private var waiting: [Waiter] = []
    private let store: BagStore

    init(refusing refusals: Int, over store: BagStore) {
        self.refusalsLeft = refusals
        self.store = store
    }

    nonisolated func getBag(for session: Session) -> Bag {
        store.getBag(for: session)
    }

    func setBag(_ bag: Bag, for session: Session) async throws {
        let refuses = refusalsLeft > 0
        refusalsLeft = max(0, refusalsLeft - 1)
        if refuses { throw Refused() }
        try await store.setBag(bag, for: session)

        let owner = session.user?.id.rawValue
        kept[owner] = bag
        let answered = waiting.filter { $0.owner == owner && $0.bag == bag }
        waiting.removeAll { $0.owner == owner && $0.bag == bag }
        answered.forEach { $0.kept.resume() }
    }

    func untilKept(_ bag: Bag, for session: Session) async {
        let owner = session.user?.id.rawValue
        if kept[owner] == bag || store.getBag(for: session) == bag { return }
        await withCheckedContinuation { (kept: CheckedContinuation<Void, Never>) in
            waiting.append(Waiter(owner: owner, bag: bag, kept: kept))
        }
    }
}
