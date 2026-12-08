import Foundation
import SessionTestSupport
import TestClock
import Testing
import Tracking
import TrackingTestSupport
import Session
@testable import AccountUI
@testable import AccountUITestSupport

@MainActor
@Suite("Account screen")
struct AccountScreenViewModelTests {
    private func makeViewModel(
        checkSession: StubCheckSessionUseCase,
        observeSession: SpyObserveSessionUseCase,
        logoutUseCase: SpyLogoutUseCase
    ) -> AccountScreenViewModel {
        AccountScreenViewModel(
            checkSession: checkSession,
            observeSession: observeSession,
            logoutUseCase: logoutUseCase,
            navigation: SpyAccountNavigation(),
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase()
        )
    }

    @Test("Appearing reads who is currently signed in")
    func loadsTheCurrentSession() {
        let checkSession = StubCheckSessionUseCase(.guest)
        checkSession.session = .authenticated(.fixture())
        let viewModel = makeViewModel(
            checkSession: checkSession,
            observeSession: SpyObserveSessionUseCase(initial: .authenticated(.fixture())),
            logoutUseCase: SpyLogoutUseCase()
        )

        viewModel.onAppear()

        #expect(viewModel.currentUser == .fixture())
    }

    @Test("A guest has nobody to show")
    func guestHasNoCurrentUser() {
        let viewModel = makeViewModel(
            checkSession: StubCheckSessionUseCase(.guest),
            observeSession: SpyObserveSessionUseCase(.guest),
            logoutUseCase: SpyLogoutUseCase()
        )

        viewModel.onAppear()

        #expect(viewModel.currentUser == nil)
    }

    @Test("Appearing subscribes to session changes only once, however often it happens")
    func subscribesOnce() {
        let observeSession = SpyObserveSessionUseCase(.guest)
        let viewModel = makeViewModel(
            checkSession: StubCheckSessionUseCase(.guest),
            observeSession: observeSession,
            logoutUseCase: SpyLogoutUseCase()
        )

        viewModel.onAppear()
        viewModel.onAppear()
        viewModel.onAppear()

        #expect(observeSession.callCount == 1)
    }

    @Test("Signing in after arriving updates who is shown")
    func followsSessionChanges() async {
        let observeSession = SpyObserveSessionUseCase(.guest)
        let viewModel = makeViewModel(
            checkSession: StubCheckSessionUseCase(.guest),
            observeSession: observeSession,
            logoutUseCase: SpyLogoutUseCase()
        )
        viewModel.onAppear()

        observeSession.send(.authenticated(.fixture()))
        await until { viewModel.currentUser == .fixture() }

        #expect(viewModel.currentUser == .fixture())
    }

    @Test("Logging out calls the use case")
    func logsOut() async {
        let logoutUseCase = SpyLogoutUseCase()
        let viewModel = makeViewModel(
            checkSession: StubCheckSessionUseCase(.guest),
            observeSession: SpyObserveSessionUseCase(.guest),
            logoutUseCase: logoutUseCase
        )

        await viewModel.didTapLogOut(in: .screen("account"))

        #expect(logoutUseCase.callCount == 1)
    }

    @Test("A second tap on log out is ignored while the first is still being answered")
    func ignoresASecondLogOutTap() async {
        let logoutUseCase = SpyLogoutUseCaseThatWaits()
        let viewModel = AccountScreenViewModel(
            checkSession: StubCheckSessionUseCase(.guest),
            observeSession: SpyObserveSessionUseCase(.guest),
            logoutUseCase: logoutUseCase,
            navigation: SpyAccountNavigation(),
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase()
        )

        let first = Task { await viewModel.didTapLogOut(in: .screen("account")) }
        await logoutUseCase.asked(1)
        await viewModel.didTapLogOut(in: .screen("account"))
        logoutUseCase.finish(ask: 1)
        await first.value

        #expect(logoutUseCase.callCount == 1)
    }

    @Test("Log out can be tapped again once the first has been answered")
    func logsOutAgainOnceAnswered() async {
        let logoutUseCase = SpyLogoutUseCaseThatWaits()
        let viewModel = AccountScreenViewModel(
            checkSession: StubCheckSessionUseCase(.guest),
            observeSession: SpyObserveSessionUseCase(.guest),
            logoutUseCase: logoutUseCase,
            navigation: SpyAccountNavigation(),
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase()
        )

        let first = Task { await viewModel.didTapLogOut(in: .screen("account")) }
        await logoutUseCase.asked(1)
        logoutUseCase.finish(ask: 1)
        await first.value
        let second = Task { await viewModel.didTapLogOut(in: .screen("account")) }
        await logoutUseCase.asked(2)
        logoutUseCase.finish(ask: 2)
        await second.value

        #expect(logoutUseCase.callCount == 2)
    }
}
