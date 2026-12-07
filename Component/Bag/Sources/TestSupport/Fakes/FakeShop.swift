public import Bag
public import Product

@MainActor
public final class FakeShop: BagRepository {
    private let repository: FakeBagRepository
    private var holdsTheNextLookup = false
    private var releaseTheLookup: CheckedContinuation<Void, Never>?
    private var announceTheAsk: CheckedContinuation<Void, Never>?

    public private(set) var lookups: [[ProductID]] = []
    public var catalog: [Product]
    public var cannotBeReached = false

    public var currentBag: Bag { repository.bag }

    public init(bag: Bag = Bag(), catalog: [Product] = []) {
        self.repository = FakeBagRepository(bag: bag)
        self.catalog = catalog
    }

    public func holdTheNextLookup() {
        holdsTheNextLookup = true
    }

    public func untilAsked() async {
        guard releaseTheLookup == nil else { return }
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            announceTheAsk = continuation
        }
    }

    public func answerNow() {
        releaseTheLookup?.resume()
        releaseTheLookup = nil
    }

    public var observeBag: ObserveBagUseCase { DefaultObserveBagUseCase(repository: self) }
    public var setBagItem: SetBagItemUseCase { DefaultSetBagItemUseCase(repository: self) }
    public var checkBag: CheckBagUseCase {
        DefaultCheckBagUseCase(repository: self, lookUpProducts: lookUpProducts)
    }

    public nonisolated var lookUpProducts: LookUpProductsUseCase { Lookup(shop: self) }

    public var bag: Bag { repository.bag }

    public func bagValues() -> AsyncStream<Bag> { repository.bagValues() }

    public func save(_ bag: Bag) {
        repository.save(bag)
    }

    fileprivate func lookUp(_ ids: [ProductID]) async -> Result<[Product], ProductError> {
        await waitIfHolding()
        guard !cannotBeReached else { return .failure(.unavailable) }
        lookups.append(ids)
        return .success(catalog.filter { ids.contains($0.id) })
    }

    private func waitIfHolding() async {
        guard holdsTheNextLookup else { return }
        holdsTheNextLookup = false
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            releaseTheLookup = continuation
            announceTheAsk?.resume()
            announceTheAsk = nil
        }
    }

    private struct Lookup: LookUpProductsUseCase {
        let shop: FakeShop

        func callAsFunction(ids: [ProductID]) async -> Result<[Product], ProductError> {
            await shop.lookUp(ids)
        }
    }
}
