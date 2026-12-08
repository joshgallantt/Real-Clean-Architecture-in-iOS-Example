import Bag
import BagData
import Session

@MainActor
final class FakeReluctantBagStore: BagStore {
    struct Refused: Error {}

    private struct Waiter {
        let key: String
        let bag: Bag
        let kept: CheckedContinuation<Void, Never>
    }

    private var refusalsLeft: Int
    private var kept: [String: Bag]
    private var waiting: [Waiter] = []

    init(refusing refusals: Int, keeping kept: [String: Bag]) {
        self.refusalsLeft = refusals
        self.kept = kept
    }

    func getBag(for session: Session) -> Bag {
        guard let bag = kept[BagKey(for: session).name] else { return Bag() }
        return bag
    }

    func setBag(_ bag: Bag, for session: Session) throws {
        let refuses = refusalsLeft > 0
        refusalsLeft = max(0, refusalsLeft - 1)
        if refuses { throw Refused() }

        let key = BagKey(for: session).name
        kept[key] = bag
        let answered = waiting.filter { $0.key == key && $0.bag == bag }
        waiting.removeAll { $0.key == key && $0.bag == bag }
        answered.forEach { $0.kept.resume() }
    }

    func untilKept(_ bag: Bag, for session: Session) async {
        if getBag(for: session) == bag { return }
        await withCheckedContinuation { (kept: CheckedContinuation<Void, Never>) in
            waiting.append(Waiter(key: BagKey(for: session).name, bag: bag, kept: kept))
        }
    }
}
