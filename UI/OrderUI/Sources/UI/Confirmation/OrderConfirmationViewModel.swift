public import Foundation
public import Tracking

@MainActor
@Observable
public final class OrderConfirmationViewModel {
    let order: OrderSummary

    private let trackElementView: TrackElementViewUseCase
    private let trackElementInteraction: TrackElementInteractionUseCase

    public init(
        order: OrderSummary,
        trackElementView: TrackElementViewUseCase,
        trackElementInteraction: TrackElementInteractionUseCase
    ) {
        self.order = order
        self.trackElementView = trackElementView
        self.trackElementInteraction = trackElementInteraction
    }

    func didAppear(in context: TrackingContext) {
        trackElementView(OrderTrackingPlan.confirmation, about: [], in: context)
    }

    func didTapDone(in context: TrackingContext) {
        trackElementInteraction(OrderTrackingPlan.done, about: [], in: context)
    }
}
