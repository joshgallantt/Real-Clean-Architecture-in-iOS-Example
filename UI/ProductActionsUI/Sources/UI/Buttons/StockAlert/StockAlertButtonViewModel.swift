public import Foundation
public import Product
public import StockAlert
public import AuthUI
public import SnackbarUI
public import Tracking
import TrackingUI

@MainActor
@Observable
public final class StockAlertButtonViewModel {
    private(set) var isWaiting = false

    private let product: Product
    private let observeProductHasStockAlert: ObserveProductHasStockAlertUseCase
    private let setProductStockAlert: SetProductStockAlertUseCase
    private let authPresenter: AuthPresenting
    private let snackbarPresenter: SnackbarPresenting
    private let trackElementView: TrackElementViewUseCase
    private let trackElementInteraction: TrackElementInteractionUseCase
    @ObservationIgnored private var following: [Task<Void, Never>] = []
    public private(set) var inFlight: Task<Void, Never>?

    public init(
        product: Product,
        observeProductHasStockAlert: ObserveProductHasStockAlertUseCase,
        setProductStockAlert: SetProductStockAlertUseCase,
        authPresenter: AuthPresenting,
        snackbarPresenter: SnackbarPresenting,
        trackElementView: TrackElementViewUseCase,
        trackElementInteraction: TrackElementInteractionUseCase
    ) {
        self.product = product
        self.observeProductHasStockAlert = observeProductHasStockAlert
        self.setProductStockAlert = setProductStockAlert
        self.authPresenter = authPresenter
        self.snackbarPresenter = snackbarPresenter
        self.trackElementView = trackElementView
        self.trackElementInteraction = trackElementInteraction
    }

    deinit {
        for task in following {
            task.cancel()
        }
    }

    func onAppear() {
        guard following.isEmpty else { return }

        let values = observeProductHasStockAlert(productId: product.id)
        following.append(Task { [weak self] in
            for await value in values {
                self?.isWaiting = value
            }
        })
    }

    func didTap(in context: TrackingContext) {
        enqueue { [weak self] in
            guard let self else { return }
            let isOn = !self.isWaiting
            self.trackElementInteraction(ProductActionsTrackingPlan.stockAlert(isOn: isOn), about: self.item, in: context)
            await self.apply(isOn: isOn, in: context)
        }
    }

    func didTapRemove(in context: TrackingContext) {
        enqueue { [weak self] in
            guard let self else { return }
            self.trackElementInteraction(ProductActionsTrackingPlan.removeStockAlert, about: self.item, in: context)
            await self.apply(isOn: false, in: context)
        }
    }

    private var item: TrackedItem { TrackedProduct.item(product) }

    private func show(_ snackbar: Snackbar, in context: TrackingContext) {
        trackElementView(snackbar.trackingName, about: item, in: context)
        snackbarPresenter.show(snackbar)
    }

    private func enqueue(_ work: @escaping @MainActor () async -> Void) {
        let previous = inFlight
        inFlight = Task {
            await previous?.value
            await work()
        }
    }

    private func apply(isOn: Bool, in context: TrackingContext) async {
        switch await setProductStockAlert(productId: product.id, isOn: isOn) {
        case .success:
            isWaiting = isOn
            show(told(isOn), in: context)

        case .failure(.unauthenticated):
            guard await authPresenter.show(prompt(isOn), on: context.screen) else { return }
            await apply(isOn: isOn, in: context)

        case .failure(.unavailable):
            show(Snackbar(
                title: isOn ? "Couldn't Set a Reminder" : "Couldn't Change That",
                message: "That didn't stick. Try again?",
                icon: "bell.slash",
                action: .retry { Task { await self.apply(isOn: isOn, in: context) } }
            ), in: context)
        }
    }

    private func told(_ isOn: Bool) -> Snackbar {
        isOn
            ? Snackbar(
                title: "You're on the List",
                message: "We'll tell you the second it's back.",
                icon: "bell.fill"
            )
            : Snackbar(
                title: "Off the List",
                message: "We'll keep quiet about this one.",
                icon: "bell.slash"
            )
    }

    private func prompt(_ isOn: Bool) -> AuthenticationPrompt {
        isOn
            ? AuthenticationPrompt(
                title: "Want to Know When It's Back?",
                message: "Sign in and we'll tell you.",
                icon: "bell.fill"
            )
            : AuthenticationPrompt(
                title: "Your Stock Alerts",
                message: "Sign in to change what we tell you about.",
                icon: "bell.slash"
            )
    }
}
