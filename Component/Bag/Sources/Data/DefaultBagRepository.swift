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
    private let log = Logger(subsystem: "Bag", category: "Store")

    public init(
        store: BagStore,
        session: @escaping @MainActor () -> Session,
        sessionValues: AsyncStream<Session>,
        retryAfter: [Duration]
    ) {
        let present = session()
        self.store = store
        self.retryAfter = retryAfter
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
        let waits = [.zero] + retryAfter
        let log = log
        pendingWrite = Task {
            await previous?.value
            for wait in waits {
                try? await Task.sleep(for: wait)
                do {
                    try await store.setBag(bag, for: session)
                    return
                } catch {
                    continue
                }
            }
            log.fault("Bag could not be written to this device after \(waits.count) tries")
        }
    }

    private func followSession() {
        let present = currentSession()
        guard present.user?.id != session.user?.id else { return }
        session = present
        bags.send(store.getBag(for: present))
    }
}
