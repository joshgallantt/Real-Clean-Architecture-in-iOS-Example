import Foundation
import SessionTestSupport
import Testing
import Session
@testable import Settings

@MainActor
@Suite("Setting one setting")
struct SetSettingUseCaseTests {
    private func makeUseCase(
        repository: StubSettingsRepository,
        session: Session
    ) -> DefaultSetSettingUseCase {
        DefaultSetSettingUseCase(repository: repository, checkSession: StubCheckSessionUseCase(session))
    }

    @Test("A setting the shopper is offered is kept", arguments: SettingKey.offered(signedIn: false))
    func offeredSettingIsKept(_ key: SettingKey) async {
        let repository = StubSettingsRepository(Settings([:]))
        let useCase = makeUseCase(repository: repository, session: .guest)

        let outcome = await useCase(key, isOn: !Settings([:]).value(for: key))

        #expect(outcome.failure == nil)
        #expect(repository.settings.value(for: key) == !Settings([:]).value(for: key))
    }

    @Test(
        "A setting the shopper is not offered is refused, and the record is left exactly as it was",
        arguments: [SettingKey.favoritesStockAlertsSection]
    )
    func unofferedSettingIsRefusedAndChangesNothing(_ key: SettingKey) async {
        let before = Settings([:])
        let repository = StubSettingsRepository(before)
        let useCase = makeUseCase(repository: repository, session: .guest)

        let outcome = await useCase(key, isOn: !before.value(for: key))

        #expect(outcome.failure == .unauthenticated)
        #expect(repository.saves.isEmpty)
        #expect(repository.settings == before)
    }

    @Test("Signing in is what makes the same setting keepable")
    func signingInMakesItKeepable() async {
        let repository = StubSettingsRepository(Settings([:]))
        let useCase = makeUseCase(repository: repository, session: .shopper)

        let outcome = await useCase(.favoritesStockAlertsSection, isOn: false)

        #expect(outcome.failure == nil)
        #expect(repository.settings.value(for: .favoritesStockAlertsSection) == false)
    }
}
