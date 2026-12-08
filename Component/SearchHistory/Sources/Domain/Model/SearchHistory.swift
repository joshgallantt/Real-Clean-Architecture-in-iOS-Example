import Foundation
public import Product

public struct SearchHistory: Equatable, Sendable {
    public static let limit = 10

    public let terms: [SearchTerm]

    public init(terms: [SearchTerm]) {
        self.terms = Array(terms.prefix(Self.limit))
    }

    public var isEmpty: Bool { terms.isEmpty }

    public func recording(_ term: SearchTerm) -> SearchHistory {
        SearchHistory(terms: [term] + terms.filter { $0 != term })
    }

    public func cleared() -> SearchHistory {
        SearchHistory(terms: [])
    }
}
