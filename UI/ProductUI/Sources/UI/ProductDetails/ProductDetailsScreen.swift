public import SwiftUI
import Tracking
import TrackingUI
public import Product
import Kingfisher
import Money

public struct ProductDetailsScreen: View {
    @State private var viewModel: ProductDetailsViewModel
    private let actionButton: (Product) -> AnyView
    private let wishlistButton: AnyView

    private let buyNowButton: (Product) -> AnyView

    public init(
        viewModel: @autoclosure @escaping () -> ProductDetailsViewModel,
        actionButton: @escaping (Product) -> AnyView,
        wishlistButton: AnyView,
        buyNowButton: @escaping (Product) -> AnyView
    ) {
        self._viewModel = State(wrappedValue: viewModel())
        self.actionButton = actionButton
        self.wishlistButton = wishlistButton
        self.buyNowButton = buyNowButton
    }

    public var body: some View {
        ScrollView {
            content(for: viewModel.product)
        }
        .navigationTitle(viewModel.product.title)
        .navigationBarTitleDisplayMode(.inline)
        .onScreenAppear { viewModel.didAppear(in: $0) }
    }

    @ViewBuilder
    private func content(for product: Product) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            KFImage(URL(string: product.thumbnail))
                .resizable()
                .placeholder { ProgressView() }
                .aspectRatio(contentMode: .fit)
                .frame(maxWidth: .infinity)
                .frame(height: 280)
                .background(Color(uiColor: .secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))

            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(product.brand)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(product.title)
                        .font(.title2.bold())
                }
                Spacer()
                wishlistButton
            }

            HStack(spacing: 16) {
                Text(product.price.formatted())
                    .font(.title3.weight(.semibold))
                Label(String(format: "%.1f", product.rating), systemImage: "star.fill")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(availabilityText(product.availability))
                    .font(.caption.weight(.medium))
                    .foregroundStyle(product.availability.isAvailable ? .green : .red)
            }

            actionButton(product)

            if product.availability.isAvailable {
                buyNowButton(product)
            }

            Text(product.description)
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .padding()
    }

    private func availabilityText(_ availability: Availability) -> String {
        switch availability {
        case .inStock: "In stock"
        case .outOfStock: "Sold out"
        }
    }
}
