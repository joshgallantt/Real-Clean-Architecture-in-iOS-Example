public import Bag
public import Session

@MainActor
public protocol BagStore {
    func getBag(for session: Session) -> Bag
    func setBag(_ bag: Bag, for session: Session) throws
}
