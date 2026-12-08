import Foundation
import Testing
@testable import Settings

@MainActor
@Suite("Observing whether one setting is on")
struct ObserveSettingUseCaseTests {
    @Test("A setting nobody has touched is worth its default", arguments: SettingKey.allCases)
    func untouched(_ key: SettingKey) async {
        var published = DefaultObserveSettingUseCase(repository: StubSettingsRepository(Settings([:])))
            .callAsFunction(key)
            .makeAsyncIterator()

        #expect(await published.next() == Settings([:]).value(for: key))
    }

    @Test("It publishes again the moment that setting changes, and not when another one does")
    func republishesForItsOwnKeyOnly() async {
        let repository = StubSettingsRepository(Settings([:]))
        var published = DefaultObserveSettingUseCase(repository: repository)
            .callAsFunction(.bagChangesSection)
            .makeAsyncIterator()
        #expect(await published.next() == true)

        repository.send(Settings([.pushNotifications: true]))
        repository.send(Settings([.pushNotifications: true, .bagChangesSection: false]))

        #expect(await published.next() == false)
    }
}
