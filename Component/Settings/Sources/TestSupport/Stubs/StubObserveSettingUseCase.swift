import Broadcast
public import Settings

@MainActor
public final class StubObserveSettingUseCase: ObserveSettingUseCase {
    private let turnedOff: MainBroadcast<Set<SettingKey>>

    public init(turnedOff: Set<SettingKey>) {
        self.turnedOff = MainBroadcast(turnedOff)
    }

    public func callAsFunction(_ key: SettingKey) -> AsyncStream<Bool> {
        turnedOff.values { !$0.contains(key) }
    }

    public func turn(_ key: SettingKey, on isOn: Bool) {
        turnedOff.send(isOn ? turnedOff.value.subtracting([key]) : turnedOff.value.union([key]))
    }
}
