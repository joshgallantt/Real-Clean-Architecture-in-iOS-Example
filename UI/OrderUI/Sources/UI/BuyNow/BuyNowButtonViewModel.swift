public import Foundation
import Money
public import Order
public import Product
public import AuthUI
public import SnackbarUI
public import Tracking
import TrackingUI

@MainActor
@Observable
public final class BuyNowButtonViewModel {
    @ObservationIgnored public private(set) var inFlight: Task<Void, Never>?
    private(set) var isPlacing = false
    private var unsettled = UnsettledPayment()

    private let product: Product
    private let placeOrder: PlaceOrderUseCase
    private let authPresenter: AuthPresenting
    private let snackbarPresenter: SnackbarPresenting
    private let confirm: (Order, String) -> Void
    private let trackElementView: TrackElementViewUseCase
    private let trackElementInteraction: TrackElementInteractionUseCase
    private let trackEvent: TrackEventUseCase

    public init(
        product: Product,
        placeOrder: PlaceOrderUseCase,
        authPresenter: AuthPresenting,
        snackbarPresenter: SnackbarPresenting,
        confirm: @escaping (Order, String) -> Void,
        trackElementView: TrackElementViewUseCase,
        trackElementInteraction: TrackElementInteractionUseCase,
        trackEvent: TrackEventUseCase
    ) {
        self.product = product
        self.placeOrder = placeOrder
        self.authPresenter = authPresenter
        self.snackbarPresenter = snackbarPresenter
        self.confirm = confirm
        self.trackElementView = trackElementView
        self.trackElementInteraction = trackElementInteraction
        self.trackEvent = trackEvent
    }

    var priceLabel: String { product.price.formatted() }

    func didTap(in context: TrackingContext) {
        guard !isPlacing else { return }
        isPlacing = true
        trackElementInteraction(OrderTrackingPlan.buyNow, about: [item], in: context)
        report(.checkoutStarted, about: whatTheyAreBuying, properties: [:], in: context)
        inFlight = Task {
            defer { isPlacing = false }
            await buy(in: context)
        }
    }

    private var whatTheyAreBuying: [OrderLine] {
        [OrderLine(productId: product.id, quantity: 1, pricePaid: product.price)]
    }

    private var item: TrackedItem { TrackedProduct.item(product) }

    private func report(_ name: EventName, about lines: [OrderLine], properties: [String: String], in context: TrackingContext) {
        let items = lines
            .filter { $0.productId == product.id }
            .map { TrackedProduct.item(product, price: $0.pricePaid, quantity: $0.quantity) }
        guard !items.isEmpty else { return }
        trackEvent(TrackingEvent(name: name, context: context, items: items, properties: properties))
    }

    private func show(_ snackbar: Snackbar, in context: TrackingContext) {
        trackElementView(snackbar.trackingName, about: [item], in: context)
        snackbarPresenter.show(snackbar)
    }

    private func buy(in context: TrackingContext) async {
        let lines = whatTheyAreBuying
        switch await placeOrder(lines, attempt: unsettled.attempt(for: lines)) {
        case .success(let order):
            unsettled.settle()
            report(.orderCompleted, about: order.lines, properties: ["order_id": order.id.rawValue], in: context)
            confirm(order, context.screen)

        case .failure(.unauthenticated):
            let signedIn = await authPresenter.show(AuthenticationPrompt(
                title: "Almost Yours",
                message: "Sign in so we know where to send it.",
                icon: "bag.fill"
            ), on: context.screen)
            guard signedIn else { return }
            await buy(in: context)

        case .failure(.paymentDeclined):
            unsettled.settle()
            show(Snackbar(
                title: "Payment Declined",
                message: "That card didn't go through. Try another one.",
                icon: "creditcard.trianglebadge.exclamationmark",
                action: nil
            ), in: context)

        case .failure(.unavailable):
            show(Snackbar(
                title: "That Didn't Go Through",
                message: "Our end, not yours. Give it another go.",
                icon: "exclamationmark.triangle",
                action: .retry { self.didTap(in: context) }
            ), in: context)

        case .failure(.nothingToOrder):
            show(Snackbar(
                title: "Nothing to Buy",
                message: "There was nothing in this order.",
                icon: "exclamationmark.triangle",
                action: nil
            ), in: context)
        }
    }
}
