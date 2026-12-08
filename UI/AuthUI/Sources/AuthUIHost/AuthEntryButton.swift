import SwiftUI
import Tracking
import TrackingUI

@MainActor
@Observable
final class AuthEntryButtonViewModel {
    @ObservationIgnored private(set) var inFlight: Task<Void, Never>?
    @ObservationIgnored private var isSigningIn = false

    private let element: String
    private let authenticate: @MainActor (String) async -> Bool
    private let trackElementInteraction: TrackElementInteractionUseCase
    private let onAuthenticated: () -> Void

    init(
        element: String,
        authenticate: @escaping @MainActor (String) async -> Bool,
        trackElementInteraction: TrackElementInteractionUseCase,
        onAuthenticated: @escaping () -> Void
    ) {
        self.element = element
        self.authenticate = authenticate
        self.trackElementInteraction = trackElementInteraction
        self.onAuthenticated = onAuthenticated
    }

    func didTap(in context: TrackingContext) {
        guard !isSigningIn else { return }
        isSigningIn = true
        trackElementInteraction(element, about: [], in: context)
        inFlight = Task {
            let signedIn = await authenticate(context.screen)
            isSigningIn = false
            if signedIn { onAuthenticated() }
        }
    }
}

struct AuthEntryButton: View {
    @Environment(\.trackingContext) private var trackingContext
    @State var viewModel: AuthEntryButtonViewModel
    let title: String

    var body: some View {
        Button {
            viewModel.didTap(in: trackingContext)
        } label: {
            Text(title).frame(maxWidth: .infinity)
        }
    }
}
