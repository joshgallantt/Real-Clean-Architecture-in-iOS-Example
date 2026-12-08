import Broadcast
public import Wishlist
public import WishlistData
public import Session

public struct WishlistDI {
    private let repository: WishlistRepository

    public let observeWishlistUseCase: ObserveWishlistUseCase
    public let observeProductIsWishlistedUseCase: ObserveProductIsWishlistedUseCase
    public let setProductIsWishlistedUseCase: SetProductIsWishlistedUseCase

    @MainActor
    public init(
        checkSession: CheckSessionUseCase,
        observeSession: ObserveSessionUseCase,
        store: WishlistStore
    ) {
        let repository = DefaultWishlistRepository(
            store: store,
            owner: { Self.owner(for: checkSession()) },
            ownerValues: observeSession().distinct(Self.owner(for:))
        )
        self.repository = repository

        self.observeWishlistUseCase = DefaultObserveWishlistUseCase(repository: repository)
        self.observeProductIsWishlistedUseCase = DefaultObserveProductIsWishlistedUseCase(repository: repository)
        self.setProductIsWishlistedUseCase = DefaultSetProductIsWishlistedUseCase(
            repository: repository,
            checkSession: checkSession
        )
    }

    private static func owner(for session: Session) -> UserID? {
        switch session {
        case .guest:
            nil
        case .authenticated(let user):
            user.id
        }
    }
}
