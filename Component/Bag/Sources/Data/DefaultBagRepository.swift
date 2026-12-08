import Broadcast
import Foundation
import OSLog
public import Bag
public import Session

@MainActor
public final class DefaultBagRepository: BagRepository {
    private let store: BagStore
    private let bags: MainBroadcast<Bag>
    private let currentSession: @MainActor () -> Session
    private var session: Session
    private var pendingWrite: Task<Void, Never>?
    private let retryAfter: [Duration]
    private let clock: any Clock<Duration>
    private let log = Logger(subsystem: "Bag", category: "Store")

    public init(
        store: BagStore,
        session: @escaping @MainActor () -> Session,
        sessionValues: AsyncStream<Session>,
        retryAfter: [Duration],
        clock: any Clock<Duration>
    ) {
        let present = session()
        self.store = store
        self.retryAfter = retryAfter
        self.clock = clock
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

        let store = store
        let session = session
        let previous = pendingWrite
        let retryAfter = retryAfter
        let clock = clock
        let log = log
        pendingWrite = Task {
            await previous?.value
            if await Self.kept(bag, for: session, in: store) { return }
            for wait in retryAfter {
                try? await clock.sleep(for: wait)
                if await Self.kept(bag, for: session, in: store) { return }
            }
            log.fault("Bag could not be written to this device after \(retryAfter.count + 1) tries")
        }
    }

    private static func kept(_ bag: Bag, for session: Session, in store: BagStore) async -> Bool {
        do {
            try await store.setBag(bag, for: session)
            return true
        } catch {
            return false
        }
    }

    private func followSession() {
        let present = currentSession()
        guard present.user?.id != session.user?.id else { return }
        session = present
        bags.send(store.getBag(for: present))
    }
}
