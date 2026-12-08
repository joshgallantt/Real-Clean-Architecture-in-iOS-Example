public import SwiftUI
public import Tracking

extension View {
    public func trackingScreen(_ screen: String) -> some View {
        environment(\.trackingScope, .screen(screen))
    }

    public func trackingList(_ list: TrackingContext.List) -> some View {
        transformEnvironment(\.trackingScope) { $0 = $0.entering(list) }
    }

    public func trackingPosition(_ index: Int) -> some View {
        transformEnvironment(\.trackingScope) { $0 = $0.at(index) }
    }

    public func onScreenAppear(perform action: @escaping (TrackingContext) -> Void) -> some View {
        modifier(ScreenAppearModifier(action: action))
    }

    public func onImpression(perform action: @escaping (TrackingContext) -> Void) -> some View {
        modifier(ImpressionModifier(action: action))
    }
}

private struct ScreenAppearModifier: ViewModifier {
    @Environment(\.trackingContext) private var context
    let action: (TrackingContext) -> Void

    @Environment(\.trackingTime) private var time
    @State private var presence = Presence()

    func body(content: Content) -> some View {
        ZStack { content }.background {
            Color.clear
                .onAppear {
                    if presence.isArrival(at: time.instant) { action(context) }
                }
                .onDisappear { presence.left(at: time.instant) }
        }
    }
}

private struct ImpressionModifier: ViewModifier {
    @Environment(\.trackingContext) private var context
    let action: (TrackingContext) -> Void

    static let threshold = 0.5

    @Environment(\.trackingTime) private var time
    @State private var presence = Presence()

    func body(content: Content) -> some View {
        content.onScrollVisibilityChange(threshold: Self.threshold) { isVisible in
            if !isVisible {
                presence.left(at: time.instant)
            } else if presence.isArrival(at: time.instant) {
                action(context)
            }
        }
    }
}
