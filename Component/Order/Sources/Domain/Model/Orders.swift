public struct Orders: Equatable, Sendable {
    public let all: [Order]

    public init(_ all: [Order]) {
        var seen: Set<OrderID> = []
        self.all = all
            .filter { seen.insert($0.id).inserted }
            .sorted { $0.placedAt > $1.placedAt }
    }

    public var isEmpty: Bool { all.isEmpty }

    public var count: Int { all.count }

    public func adding(_ order: Order) -> Orders {
        Orders(all + [order])
    }
}
