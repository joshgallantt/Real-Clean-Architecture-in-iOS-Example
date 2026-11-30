import SwiftUI
import UIKit

public struct SnapshotVariant: Equatable, Sendable {
    public enum Appearance: String, CaseIterable, Sendable {
        case light
        case dark
    }

    public enum TextSize: String, CaseIterable, Sendable {
        case standard
        case accessibility
    }

    public enum Direction: String, CaseIterable, Sendable {
        case leftToRight
        case rightToLeft
    }

    public let appearance: Appearance
    public let textSize: TextSize
    public let direction: Direction

    public init(appearance: Appearance, textSize: TextSize, direction: Direction) {
        self.appearance = appearance
        self.textSize = textSize
        self.direction = direction
    }

    public static let baseline = SnapshotVariant(appearance: .light, textSize: .standard, direction: .leftToRight)

    public static let pairwise = [
        baseline,
        SnapshotVariant(appearance: .dark, textSize: .accessibility, direction: .leftToRight),
        SnapshotVariant(appearance: .light, textSize: .accessibility, direction: .rightToLeft),
        SnapshotVariant(appearance: .dark, textSize: .standard, direction: .rightToLeft)
    ]

    public var name: String {
        "\(appearance.rawValue)-\(textSize.rawValue)-\(direction.rawValue)"
    }

    var traits: UITraitCollection {
        UITraitCollection { traits in
            traits.userInterfaceStyle = appearance == .dark ? .dark : .light
            traits.preferredContentSizeCategory = textSize == .accessibility ? .accessibilityLarge : .large
            traits.layoutDirection = direction == .rightToLeft ? .rightToLeft : .leftToRight
        }
    }

    var layoutDirection: LayoutDirection {
        direction == .rightToLeft ? .rightToLeft : .leftToRight
    }
}
