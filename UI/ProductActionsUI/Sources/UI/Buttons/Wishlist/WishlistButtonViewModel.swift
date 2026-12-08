public import Foundation
public import Product
public import Wishlist
public import AuthUI
public import SnackbarUI
public import Tracking
import TrackingUI

@MainActor
@Observable
public final class WishlistButtonViewModel {
    private(set) var isInWishlist = false

    private let product: Product
    private let observeProductIsWishlisted: ObserveProductIsWishlistedUseCase
    private let setProductIsWishlisted: SetProductIsWishlistedUseCase
    private let authPresenter: AuthPresenting
    private let snackbarPresenter: SnackbarPresenting
    private let trackElementView: TrackElementViewUseCase
    private let trackElementInteraction: TrackElementInteractionUseCase
    private let trackEvent: TrackEventUseCase
    @ObservationIgnored private var following: [Task<Void, Never>] = []
    @ObservationIgnored private var isAnswering = false
    public private(set) var inFlight: Task<Void, Never>?

    public init(
        product: Product,
        observeProductIsWishlisted: ObserveProductIsWishlistedUseCase,
        setProductIsWishlisted: SetProductIsWishlistedUseCase,
        authPresenter: AuthPresenting,
        snackbarPresenter: SnackbarPresenting,
        trackElementView: TrackElementViewUseCase,
        trackElementInteraction: TrackElementInteractionUseCase,
        trackEvent: TrackEventUseCase
    ) {
        self.product = product
        self.observeProductIsWishlisted = observeProductIsWishlisted
        self.setProductIsWishlisted = setProductIsWishlisted
        self.authPresenter = authPresenter
        self.snackbarPresenter = snackbarPresenter
        self.trackElementView = trackElementView
        self.trackElementInteraction = trackElementInteraction
        self.trackEvent = trackEvent
    }

    deinit {
        for task in following {
            task.cancel()
        }
    }

    func onAppear() {
        guard following.isEmpty else { return }

        let values = observeProductIsWishlisted(productId: product.id)
        following.append(Task { [weak self] in
            for await value in values {
                self?.isInWishlist = value
            }
        })
    }

    func didTap(in context: TrackingContext) {
        guard !isAnswering else { return }
        let isWishlisted = !isInWishlist
        trackElementInteraction(ProductActionsTrackingPlan.wishlist(isOn: isWishlisted), about: item, in: context)
        answer(isWishlisted: isWishlisted, in: context)
    }

    private var item: TrackedItem { TrackedProduct.item(product) }

    private func saved(in context: TrackingContext) -> TrackingEvent {
        TrackingEvent(name: .productAddedToWishlist, context: context, items: [item], properties: [:])
    }

    private func show(_ snackbar: Snackbar, in context: TrackingContext) {
        trackElementView(snackbar.trackingName, about: item, in: context)
        snackbarPresenter.show(snackbar)
    }

    private func answer(isWishlisted: Bool, in context: TrackingContext) {
        guard !isAnswering else { return }
        isAnswering = true
        inFlight = Task { [weak self] in
            await self?.apply(isWishlisted: isWishlisted, in: context)
            self?.isAnswering = false
        }
    }

    private func apply(isWishlisted: Bool, in context: TrackingContext) async {
        switch await setProductIsWishlisted(productId: product.id, isWishlisted: isWishlisted) {
        case .success:
            if isWishlisted { trackEvent(saved(in: context)) }
            show(told(isWishlisted), in: context)

        case .failure(.unauthenticated):
            guard await authPresenter.show(prompt(isWishlisted), on: context.screen) else { return }
            await apply(isWishlisted: isWishlisted, in: context)

        case .failure(.unavailable):
            show(Snackbar(
                title: isWishlisted ? "Didn't Save" : "Didn't Change",
                message: "That didn't stick. Try again?",
                icon: "heart.slash",
                action: .retry { [weak self] in self?.answer(isWishlisted: isWishlisted, in: context) }
            ), in: context)
        }
    }

    private func told(_ isWishlisted: Bool) -> Snackbar {
        isWishlisted
            ? Snackbar(
                title: "Saved",
                message: "It's in your faves.",
                icon: "heart.fill"
            )
            : Snackbar(
                title: "Unsaved",
                message: "Gone from your faves.",
                icon: "heart.slash"
            )
    }

    private func prompt(_ isWishlisted: Bool) -> AuthenticationPrompt {
        isWishlisted
            ? AuthenticationPrompt(
                title: "Keep Your Faves",
                message: "Sign in and everything you save sticks around.",
                icon: "heart.fill"
            )
            : AuthenticationPrompt(
                title: "Your Faves",
                message: "Sign in to change what you've saved.",
                icon: "heart.slash"
            )
    }
}
