import Testing
@testable import SnapshotTestSupport

@Suite("The variants every screen is pictured in")
struct PairwiseCoverageTests {
    private let variants = SnapshotVariant.pairwise

    @Test("Every appearance is pictured with every text size")
    func appearanceWithTextSize() {
        for appearance in SnapshotVariant.Appearance.allCases {
            for textSize in SnapshotVariant.TextSize.allCases {
                #expect(variants.contains { $0.appearance == appearance && $0.textSize == textSize })
            }
        }
    }

    @Test("Every appearance is pictured in every direction")
    func appearanceWithDirection() {
        for appearance in SnapshotVariant.Appearance.allCases {
            for direction in SnapshotVariant.Direction.allCases {
                #expect(variants.contains { $0.appearance == appearance && $0.direction == direction })
            }
        }
    }

    @Test("Every text size is pictured in every direction")
    func textSizeWithDirection() {
        for textSize in SnapshotVariant.TextSize.allCases {
            for direction in SnapshotVariant.Direction.allCases {
                #expect(variants.contains { $0.textSize == textSize && $0.direction == direction })
            }
        }
    }

    @Test("No two variants are filed under the same name")
    func namesAreDistinct() {
        #expect(Set(variants.map(\.name)).count == variants.count)
    }

    @Test("The picture every screen already had is still taken")
    func baselineIsKept() {
        #expect(variants.contains(.baseline))
    }
}
