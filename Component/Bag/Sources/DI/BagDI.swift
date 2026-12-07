import Combine
import Foundation
public import Bag
public import BagData
public import Product
public import Session

/// Martin, *Clean Architecture* (2017), Ch. 26 — The Main Component: wiring, and nothing else. It
/// is the only thing that knows the concrete types, so it is the only thing that has to change when
/// one is swapped. Not unit tested — there is no behaviour here to test.
///
/// Fowler, *Inversion of Control Containers and the Dependency Injection Pattern* (2004) —
/// Dependency Injection.
public struct BagDI {
    private let repository: BagRepository

    public let observeBagUseCase: ObserveBagUseCase
    public let setBagItemUseCase: SetBagItemUseCase
    public let checkBagUseCase: CheckBagUseCase

    @MainActor
    public init(
        getSession: GetSessionUseCase,
        observeSession: ObserveSessionUseCase,
        lookUpProducts: LookUpProductsUseCase,
        store: BagStore = FileBagStore(),
        retryWritesAfter: [Duration]
    ) {
        /// Evans, *Domain-Driven Design* (2003), Ch. 14 — Bounded Context: the session reaches storage here, at the wiring
        /// boundary, and nowhere else decides whose data is live. What the repository receives is who the bag
        /// belongs to.
        let repository = DefaultBagRepository(
            store: store,
            session: getSession(),
            sessionPublisher: observeSession()
                .removeDuplicates(by: { $0.user?.id == $1.user?.id })
                .eraseToAnyPublisher(),
            retryAfter: retryWritesAfter
        )
        self.repository = repository

        self.observeBagUseCase = DefaultObserveBagUseCase(repository: repository)
        self.setBagItemUseCase = DefaultSetBagItemUseCase(repository: repository)
        self.checkBagUseCase = DefaultCheckBagUseCase(
            repository: repository,
            lookUpProducts: lookUpProducts
        )
    }
}
