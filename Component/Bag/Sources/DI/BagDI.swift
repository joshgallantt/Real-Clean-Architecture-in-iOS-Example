import Foundation
public import Bag
public import BagData
public import Product
public import Session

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
        store: BagStore,
        retryWritesAfter: [Duration],
        clock: any Clock<Duration>
    ) {
        let repository = DefaultBagRepository(
            store: store,
            session: { getSession() },
            sessionValues: observeSession(),
            retryAfter: retryWritesAfter,
            clock: clock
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
