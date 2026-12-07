import Broadcast
public import Settings

@MainActor
public final class SpyObserveOfferedSettingsUseCase: ObserveOfferedSettingsUseCase {
    private let broadcast: MainBroadcast<[Setting]>
    public private(set) var callCount = 0

    public init(_ settings: [Setting] = []) {
        broadcast = MainBroadcast(settings)
    }

    public func callAsFunction() -> AsyncStream<[Setting]> {
        callCount += 1
        return broadcast.values()
    }

    public func send(_ settings: [Setting]) { broadcast.send(settings) }
}
