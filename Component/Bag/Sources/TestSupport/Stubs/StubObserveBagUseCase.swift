public import Bag
import Broadcast

@MainActor
public final class StubObserveBagUseCase: ObserveBagUseCase {
    private let broadcast: MainBroadcast<Bag>

    public init(_ bag: Bag = Bag()) {
        broadcast = MainBroadcast(bag)
    }

    public var bag: Bag { broadcast.value }

    public func callAsFunction() -> AsyncStream<Bag> { broadcast.values() }
}
