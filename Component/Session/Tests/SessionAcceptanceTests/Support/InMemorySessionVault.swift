import Foundation
import SessionData

@MainActor
final class InMemorySessionVault: SessionVault {
    private var kept: Data?

    func read() -> Data? {
        kept
    }

    func write(_ data: Data) {
        kept = data
    }

    func remove() {
        kept = nil
    }
}
