import Foundation
import SessionTestSupport
import Testing
import Session
@testable import Settings

@MainActor
@Suite("Observing the settings a shopper is offered")
struct ObserveOfferedSettingsUseCaseTests {
    private func makeUseCase(
        settings: StubSettingsRepository,
        session: SpyObserveSessionUseCase
    ) -> DefaultObserveOfferedSettingsUseCase {
        DefaultObserveOfferedSettingsUseCase(repository: settings, observeSession: session)
    }

    @Test("A guest is published the settings they are offered, with the values they hold")
    func aGuestIsPublishedWhatTheyAreOffered() async throws {
        let settings = StubSettingsRepository(Settings([.pushNotifications: true]))
        var published = makeUseCase(settings: settings, session: SpyObserveSessionUseCase(.guest))
            .callAsFunction()
            .makeAsyncIterator()

        let latest = try #require(await published.next())

        #expect(latest.map(\.key) == [
            .pushNotifications,
            .bagChangesSection
        ])
        #expect(latest.first { $0.key == .pushNotifications }?.isOn == true)
    }

    @Test("A signed-in shopper is published all of them")
    func aSignedInShopperIsPublishedAllOfThem() async throws {
        var published = makeUseCase(settings: StubSettingsRepository(Settings([:])), session: SpyObserveSessionUseCase(.shopper))
            .callAsFunction()
            .makeAsyncIterator()

        let latest = try #require(await published.next())

        #expect(latest.map(\.key) == SettingKey.allCases)
    }

    @Test("It publishes again the moment a setting changes")
    func republishesWhenASettingChanges() async throws {
        let settings = StubSettingsRepository(Settings([:]))
        var published = makeUseCase(settings: settings, session: SpyObserveSessionUseCase(.guest))
            .callAsFunction()
            .makeAsyncIterator()
        let first = try #require(await published.next())
        #expect(first.first { $0.key == .pushNotifications }?.isOn == false)

        settings.send(Settings([.pushNotifications: true]))
        let second = try #require(await published.next())

        #expect(second.first { $0.key == .pushNotifications }?.isOn == true)
    }

    @Test("It publishes again the moment the shopper signs in, and again when they sign out")
    func republishesWhenTheSessionChanges() async throws {
        let session = SpyObserveSessionUseCase(.guest)
        var published = makeUseCase(settings: StubSettingsRepository(Settings([:])), session: session)
            .callAsFunction()
            .makeAsyncIterator()
        let first = try #require(await published.next())
        #expect(first.contains { $0.key.requiresAuthentication } == false)

        session.send(.shopper)
        let second = try #require(await published.next())
        #expect(second.map(\.key) == SettingKey.allCases)

        session.send(.guest)
        let third = try #require(await published.next())
        #expect(third.contains { $0.key.requiresAuthentication } == false)
    }
}
