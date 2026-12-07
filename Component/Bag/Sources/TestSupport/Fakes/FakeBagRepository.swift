public import Bag
import Broadcast

@MainActor
public final class FakeBagRepository: BagRepository {
    private let bags: MainBroadcast<Bag>

    public init(bag: Bag = Bag()) {
        bags = MainBroadcast(bag)
    }

    public var bag: Bag { bags.value }

    public func bagValues() -> AsyncStream<Bag> { bags.values() }

    public func save(_ bag: Bag) {
        bags.send(bag)
    }
}
