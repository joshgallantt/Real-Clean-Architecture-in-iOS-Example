import Bag
import BagData
import Session
import Synchronization

final class FakeReluctantBagStore: BagStore {
    struct Refused: Error {}

    private struct Waiter {
        let owner: Int?
        let bag: Bag
        let kept: CheckedContinuation<Void, Never>
    }

    private struct State {
        var refusalsLeft: Int
        var kept: [Int?: Bag] = [:]
        var waiting: [Waiter] = []
    }

    private let state: Mutex<State>
    private let store: BagStore

    init(refusing refusals: Int, over store: BagStore) {
        self.state = Mutex(State(refusalsLeft: refusals))
        self.store = store
    }

    func getBag(for session: Session) -> Bag {
        store.getBag(for: session)
    }

    func setBag(_ bag: Bag, for session: Session) async throws {
        let refuses = state.withLock { state in
            defer { state.refusalsLeft = max(0, state.refusalsLeft - 1) }
            return state.refusalsLeft > 0
        }
        if refuses { throw Refused() }
        try await store.setBag(bag, for: session)

        let owner = session.user?.id.rawValue
        let answered = state.withLock { state in
            state.kept[owner] = bag
            let answered = state.waiting.filter { $0.owner == owner && $0.bag == bag }
            state.waiting.removeAll { $0.owner == owner && $0.bag == bag }
            return answered
        }
        answered.forEach { $0.kept.resume() }
    }

    func untilKept(_ bag: Bag, for session: Session) async {
        if store.getBag(for: session) == bag { return }
        let owner = session.user?.id.rawValue
        await withCheckedContinuation { (kept: CheckedContinuation<Void, Never>) in
            let alreadyKept = state.withLock { state in
                if state.kept[owner] == bag { return true }
                state.waiting.append(Waiter(owner: owner, bag: bag, kept: kept))
                return false
            }
            if alreadyKept { kept.resume() }
        }
    }
}
