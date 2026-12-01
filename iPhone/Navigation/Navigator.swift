import SwiftUI
import Foundation
import AuthUI

@MainActor
@Observable
/// Martin, *Clean Architecture* (2017), Ch. 11 — Dependency Inversion Principle: conforms to every
/// feature's navigation protocol, so the features depend on their own declarations and never on
/// this.
final class Navigator {
    enum Tabs: Hashable {
        case home, search, bag, wishlist, account
    }

    var selectedTab: Tabs = .home
    var homePath = NavigationPath()
    var searchPath = NavigationPath()
    var bagPath = NavigationPath()
    var wishlistPath = NavigationPath()
    var accountPath = NavigationPath()

    private let authPresenter: AuthPresenting

    init(authPresenter: AuthPresenting) {
        self.authPresenter = authPresenter
    }

    // MARK: - Single entry point for all navigation (taps, deep links)

    func open(_ destination: Destination, tab: Tabs? = nil) {
        guard !destination.requiresAuthentication else {
            assertionFailure("A destination that needs an account is opened from a screen, so the sign-in sheet has one to open over")
            return
        }
        push(destination, tab: tab)
    }

    func open(_ destination: Destination, from screen: String) {
        guard destination.requiresAuthentication else {
            push(destination, tab: nil)
            return
        }
        Task { [weak self] in
            guard let self, await self.authPresenter.show(.default, on: screen) else { return }
            self.push(destination, tab: nil)
        }
    }

    // MARK: - NavigationPath controls

    private func push(_ destination: Destination, tab: Tabs?) {
        let destinationTab = tab ?? selectedTab
        if destinationTab != selectedTab {
            switch destinationTab {
            case .home: homePath = NavigationPath()
            case .search: searchPath = NavigationPath()
            case .bag: bagPath = NavigationPath()
            case .wishlist: wishlistPath = NavigationPath()
            case .account: accountPath = NavigationPath()
            }
            selectedTab = destinationTab
        }
        switch destinationTab {
        case .home: homePath.append(destination)
        case .search: searchPath.append(destination)
        case .bag: bagPath.append(destination)
        case .wishlist: wishlistPath.append(destination)
        case .account: accountPath.append(destination)
        }
    }
}
