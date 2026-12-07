public import SwiftUI
import Tracking
import TrackingUI

public struct OrderHistoryScreen: View {
    @State private var viewModel: OrderHistoryViewModel

    public init(viewModel: @autoclosure @escaping () -> OrderHistoryViewModel) {
        self._viewModel = State(wrappedValue: viewModel())
    }

    public var body: some View {
        Group {
            if viewModel.isEmpty {
                ContentUnavailableView(
                    "Nothing Yet",
                    systemImage: "shippingbox",
                    description: Text("Everything you buy lands here.")
                )
            } else {
                List(viewModel.orders) { order in
                    row(order)
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle("Your Orders")
        .navigationBarTitleDisplayMode(.inline)
        .onScreenAppear { viewModel.didAppear(in: $0) }
        .onAppear {
            viewModel.onAppear()
        }
    }

    /// What an order was, in the three facts a shopper is looking for when they come back to it:
    /// when, how much, and how many things. What those things are *called* is the catalog's to say
    /// and may no longer be true, so it is not said here.
    private func row(_ order: OrderSummary) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(order.reference)
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
                Spacer()
                Text(order.total)
                    .font(.subheadline.weight(.bold))
                    .monospacedDigit()
            }

            HStack(spacing: 6) {
                Text(order.placedOn)
                Text("·")
                Text(order.itemCount)
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}
