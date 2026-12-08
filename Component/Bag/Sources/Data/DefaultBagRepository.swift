import Broadcast
public import Bag
public import Session

@MainActor
public final class DefaultBagRepository: BagRepository {
    private let store: BagStore
    private let bags: MainBroadcast<Bag>
    private let currentSession: @MainActor () -> Session
    private var session: Session

    public init(
        store: BagStore,
        session: @escaping @MainActor () -> Session,
        sessionValues: AsyncStream<Session>
    ) {
        let present = session()
        self.store = store
        self.currentSession = session
        self.session = present
        self.bags = MainBroadcast(store.getBag(for: present))

        Task { [weak self] in
            for await _ in sessionValues {
                self?.followSession()
            }
        }
    }

    public var bag: Bag {
        followSession()
        return bags.value
    }

    public func bagValues() -> AsyncStream<Bag> {
        followSession()
        return bags.values()
    }

    public func save(_ bag: Bag) {
        followSession()
        bags.send(bag)
        store.setBag(bag, for: session)
    }

    private func followSession() {
        let present = currentSession()
        guard present.user?.id != session.user?.id else { return }
        session = present
        bags.send(store.getBag(for: present))
    }
}
