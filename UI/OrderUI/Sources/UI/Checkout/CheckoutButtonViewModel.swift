public import Foundation
public import Bag
import Money
public import Order
public import Product
public import AuthUI
public import SnackbarUI
public import Tracking
import TrackingUI

@MainActor
@Observable
public final class CheckoutButtonViewModel {
    @ObservationIgnored public private(set) var inFlight: Task<Void, Never>?
    private(set) var isPlacing = false
    private var unsettled = UnsettledPayment()

    private let bag: @MainActor () -> Bag
    private let placeOrder: PlaceOrderUseCase
    private let setBagItem: SetBagItemUseCase
    private let products: @MainActor () -> [ProductID: Product]
    private let authPresenter: AuthPresenting
    private let snackbarPresenter: SnackbarPresenting
    private let confirm: (Order, String) -> Void
    private let trackElementView: TrackElementViewUseCase
    private let trackElementInteraction: TrackElementInteractionUseCase
    private let trackEvent: TrackEventUseCase

    public init(
        bag: @escaping @MainActor () -> Bag,
        placeOrder: PlaceOrderUseCase,
        setBagItem: SetBagItemUseCase,
        authPresenter: AuthPresenting,
        snackbarPresenter: SnackbarPresenting,
        confirm: @escaping (Order, String) -> Void,
        products: @escaping @MainActor () -> [ProductID: Product],
        trackElementView: TrackElementViewUseCase,
        trackElementInteraction: TrackElementInteractionUseCase,
        trackEvent: TrackEventUseCase
    ) {
        self.bag = bag
        self.placeOrder = placeOrder
        self.setBagItem = setBagItem
        self.products = products
        self.authPresenter = authPresenter
        self.snackbarPresenter = snackbarPresenter
        self.confirm = confirm
        self.trackElementView = trackElementView
        self.trackElementInteraction = trackElementInteraction
        self.trackEvent = trackEvent
    }

    var isEmpty: Bool { bag().isEmpty }

    var totalLabel: String { bag().total?.formatted() ?? "" }

    func didTap(in context: TrackingContext) {
        guard !isPlacing else { return }
        isPlacing = true
        trackElementInteraction(OrderTrackingPlan.checkOut, about: [], in: context)
        report(.checkoutStarted, about: whatTheyAreBuying, properties: [:], in: context)
        inFlight = Task {
            defer { isPlacing = false }
            await checkOut(in: context)
        }
    }

    private var whatTheyAreBuying: [OrderLine] {
        bag().items.map {
            OrderLine(productId: $0.productId, quantity: $0.quantity, pricePaid: $0.lastKnownPrice)
        }
    }

    private func report(_ name: EventName, about lines: [OrderLine], properties: [String: String], in context: TrackingContext) {
        let named = products()
        let items = lines.compactMap { line in
            named[line.productId].map { TrackedProduct.item($0, price: line.pricePaid, quantity: line.quantity) }
        }
        guard !items.isEmpty else { return }
        trackEvent(TrackingEvent(name: name, context: context, items: items, properties: properties))
    }

    private func show(_ snackbar: Snackbar, in context: TrackingContext) {
        trackElementView(snackbar.trackingName, about: [], in: context)
        snackbarPresenter.show(snackbar)
    }

    private func checkOut(in context: TrackingContext) async {
        let lines = whatTheyAreBuying
        switch await placeOrder(lines, attempt: unsettled.attempt(for: lines)) {
        case .success(let order):
            unsettled.settle()
            report(.orderCompleted, about: order.lines, properties: ["order_id": order.id.rawValue], in: context)
            emptyTheBag()
            confirm(order, context.screen)

        case .failure(.unauthenticated):
            let signedIn = await authPresenter.show(AuthenticationPrompt(
                title: "Almost Yours",
                message: "Sign in so we know where to send it.",
                icon: "bag.fill"
            ), on: context.screen)
            guard signedIn else { return }
            await checkOut(in: context)

        case .failure(.paymentDeclined):
            unsettled.settle()
            show(Snackbar(
                title: "Payment Declined",
                message: "That card didn't go through. Your bag's still here.",
                icon: "creditcard.trianglebadge.exclamationmark",
                action: nil
            ), in: context)

        case .failure(.unavailable):
            show(Snackbar(
                title: "That Didn't Go Through",
                message: "Our end, not yours. Your bag's still here.",
                icon: "exclamationmark.triangle",
                action: .retry { self.didTap(in: context) }
            ), in: context)

        case .failure(.nothingToOrder):
            show(Snackbar(
                title: "Nothing in Your Bag",
                message: "Add something first.",
                icon: "bag",
                action: nil
            ), in: context)
        }
    }

    private func emptyTheBag() {
        for item in bag().items {
            setBagItem(item.withQuantity(0))
        }
    }
}
