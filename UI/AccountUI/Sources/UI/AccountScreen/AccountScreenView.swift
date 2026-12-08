public import SwiftUI
public import Tracking
import TrackingUI
import Session

public struct AccountScreenView: View {
    @Environment(\.trackingContext) private var trackingContext
    let viewModel: AccountScreenViewModel
    private let loginButton: AnyView

    public init(
        viewModel: AccountScreenViewModel,
        loginButton: AnyView
    ) {
        self.viewModel = viewModel
        self.loginButton = loginButton
    }

    public var body: some View {
        Form {
            Section("Account") {
                if let user = viewModel.currentUser {
                    LabeledContent("Name", value: user.name.full)
                    LabeledContent("Email", value: user.email.value)
                    Button("Log Out", role: .destructive) {
                        Task { await viewModel.didTapLogOut(in: trackingContext) }
                    }
                } else {
                    Text("You're just looking right now.")
                        .foregroundStyle(.secondary)
                    loginButton
                }
            }

            Section("Orders") {
                Button { viewModel.didTapOrders(in: trackingContext) } label: {
                    Label("Your Orders", systemImage: "shippingbox")
                }
                .foregroundStyle(.primary)
            }

            Section("Settings") {
                Button { viewModel.didTapSettings(in: trackingContext) } label: {
                    Label("Settings", systemImage: "gearshape")
                }
                .foregroundStyle(.primary)
                .accessibilityIdentifier("account.settings")
            }
        }
        .onAppear { viewModel.onAppear() }
        .onScreenAppear { viewModel.didAppear(in: $0) }
    }
}
