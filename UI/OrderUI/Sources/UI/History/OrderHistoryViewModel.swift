public import Foundation
public import Order
public import Tracking

@MainActor
@Observable
public final class OrderHistoryViewModel {
    private(set) var orders: [OrderSummary] = []

    private let observeOrders: ObserveOrdersUseCase
    private let trackScreenView: TrackScreenViewUseCase
    @ObservationIgnored private var following: [Task<Void, Never>] = []

    public init(observeOrders: ObserveOrdersUseCase, trackScreenView: TrackScreenViewUseCase) {
        self.observeOrders = observeOrders
        self.trackScreenView = trackScreenView
    }

    deinit {
        for task in following {
            task.cancel()
        }
    }

    func didAppear(in context: TrackingContext) {
        trackScreenView(context.screen)
    }

    func onAppear() {
        guard following.isEmpty else { return }

        let values = observeOrders()
        following.append(Task { [weak self] in
            for await orders in values {
                self?.orders = orders.all.map(OrderSummary.init)
            }
        })
    }

    var isEmpty: Bool { orders.isEmpty }
}
