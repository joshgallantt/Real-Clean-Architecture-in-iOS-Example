import Bag
import BagData
import Session

@MainActor
final class InMemoryBagStore: BagStore {
    private var kept: [String: Bag]

    init(keeping kept: [String: Bag]) {
        self.kept = kept
    }

    func getBag(for session: Session) -> Bag {
        guard let bag = kept[BagKey(for: session).name] else { return Bag(items: []) }
        return bag
    }

    func setBag(_ bag: Bag, for session: Session) {
        kept[BagKey(for: session).name] = bag
    }
}
