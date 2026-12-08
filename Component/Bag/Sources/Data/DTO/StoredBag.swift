public import Bag
public import Foundation

public struct StoredBag: Sendable {
    public let bag: Bag

    public init(bag: Bag) {
        self.bag = bag
    }

    public init(data: Data) throws {
        bag = try JSONDecoder().decode(BagDTO.self, from: data).toDomain()
    }

    public func data() throws -> Data {
        try JSONEncoder().encode(BagDTO(bag: bag))
    }
}
