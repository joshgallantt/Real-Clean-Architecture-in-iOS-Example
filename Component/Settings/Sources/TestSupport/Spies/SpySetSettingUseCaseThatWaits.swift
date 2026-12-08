public import Settings
import TestClock

@MainActor
public final class SpySetSettingUseCaseThatWaits: SetSettingUseCase {
    private let answers = HeldAnswers<Result<Void, SettingsError>>()

    public private(set) var calls: [(key: SettingKey, isOn: Bool)] = []

    public init() {}

    public func callAsFunction(_ key: SettingKey, isOn: Bool) async -> Result<Void, SettingsError> {
        calls.append((key, isOn))
        return await answers.answer()
    }

    public func asked(_ times: Int) async {
        await answers.asked(times)
    }

    public func answer(_ result: Result<Void, SettingsError>, toAsk number: Int) {
        answers.give(result, toAsk: number)
    }
}
