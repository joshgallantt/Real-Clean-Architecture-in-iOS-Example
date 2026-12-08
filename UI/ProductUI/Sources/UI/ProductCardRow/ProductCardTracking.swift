public import Product
public import Tracking
import TrackingUI

@MainActor
public struct ProductCardTracking {
    public static let card = "product"

    private let trackElementView: TrackElementViewUseCase
    private let trackElementInteraction: TrackElementInteractionUseCase

    public init(trackElementView: TrackElementViewUseCase, trackElementInteraction: TrackElementInteractionUseCase) {
        self.trackElementView = trackElementView
        self.trackElementInteraction = trackElementInteraction
    }

    public func seen(_ product: Product, in context: TrackingContext) {
        trackElementView(Self.card, about: [TrackedProduct.item(product)], in: context)
    }

    public func selected(_ product: Product, in context: TrackingContext) {
        trackElementInteraction(Self.card, about: [TrackedProduct.item(product)], in: context)
    }
}
