public import Foundation

@MainActor
public protocol SessionVault: Sendable {
    func read() -> Data?
    func write(_ data: Data) throws
    func remove()
}
