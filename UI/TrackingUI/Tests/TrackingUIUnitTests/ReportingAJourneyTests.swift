import SwiftUI
import Testing
import TestClock
import Tracking
import UIKit
@testable import TrackingUI

@MainActor
@Observable
private final class Journey: TrackingTime {
    var tab = 0
    var path: [Int] = []
    var screens: [String] = []
    var cardsSeen = 0
    var isSignedIn = false
    var showsFaves = false
    var instant = ContinuousClock.now

    func takesAMoment() {
        instant = instant.advanced(by: .seconds(1))
    }
}

private struct Shop: View {
    @Bindable var journey: Journey

    var body: some View {
        tabs.environment(\.trackingTime, journey)
    }

    private var tabs: some View {
        TabView(selection: $journey.tab) {
            Tab("Home", systemImage: "house", value: 0) {
                NavigationStack(path: $journey.path) {
                    ScrollView {
                        Text("card")
                            .frame(height: 80)
                            .onImpression { _ in journey.cardsSeen += 1 }
                    }
                    .onScreenAppear { journey.screens.append($0.screen) }
                    .trackingScreen("home")
                    .navigationDestination(for: Int.self) { _ in
                        Text("product")
                            .onScreenAppear { journey.screens.append($0.screen) }
                            .trackingScreen("product")
                    }
                }
            }
            Tab("Bag", systemImage: "bag", value: 1) {
                Text("bag")
                    .onScreenAppear { journey.screens.append($0.screen) }
                    .trackingScreen("bag")
            }
            Tab("Wishlist", systemImage: "heart", value: 2) {
                Group {
                    if journey.isSignedIn {
                        ScrollView { Text("faves") }
                            .onAppear { journey.showsFaves = true }
                    } else {
                        Text("sign in")
                    }
                }
                .onScreenAppear { journey.screens.append($0.screen) }
                .trackingScreen("wishlist")
            }
        }
    }
}

@MainActor
@Suite("A shopper's journey is reported as they made it, on real SwiftUI", .serialized, .timeLimit(.minutes(1)))
struct ReportingAJourneyTests {
    private let journey = Journey()
    private let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 393, height: 852))

    private func show() async {
        window.rootViewController = UIHostingController(rootView: Shop(journey: journey))
        window.makeKeyAndVisible()
        await arrives(at: "home", havingSeen: 1)
    }

    private func arrives(at screen: String, havingSeen cards: Int) async {
        let arrivals = journey.screens.count + 1
        await until { journey.screens.count >= arrivals && journey.screens.last == screen && journey.cardsSeen >= cards }
        await transitionsFinish()
        journey.takesAMoment()
    }

    private func transitionsFinish() async {
        for controller in controllers(under: window.rootViewController) {
            guard let transition = controller.transitionCoordinator else { continue }
            await withCheckedContinuation { (finished: CheckedContinuation<Void, Never>) in
                let isWaitedFor = transition.animate(alongsideTransition: nil) { _ in finished.resume() }
                if !isWaitedFor { finished.resume() }
            }
        }
    }

    private func controllers(under controller: UIViewController?) -> [UIViewController] {
        guard let controller else { return [] }
        return [controller] + controller.children.flatMap { controllers(under: $0) }
    }

    @Test("Opening a product is the product viewed, not the screen being left viewed a second time")
    func pushing() async {
        await show()

        journey.path = [1]
        await arrives(at: "product", havingSeen: 1)

        #expect(journey.screens == ["home", "product"])
        #expect(journey.cardsSeen == 1)
    }

    @Test("Going back is the screen viewed again, and what is on it seen again")
    func goingBack() async {
        await show()
        journey.path = [1]
        await arrives(at: "product", havingSeen: 1)

        journey.path = []
        await arrives(at: "home", havingSeen: 2)

        #expect(journey.screens == ["home", "product", "home"])
        #expect(journey.cardsSeen == 2)
    }

    @Test("Switching tabs and back is each screen viewed as it is arrived at")
    func switchingTabs() async {
        await show()

        journey.tab = 1
        await arrives(at: "bag", havingSeen: 1)
        journey.tab = 0
        await arrives(at: "home", havingSeen: 2)

        #expect(journey.screens == ["home", "bag", "home"])
        #expect(journey.cardsSeen == 2)
    }

    @Test("A screen that changes what it shows while the shopper is on another tab is not viewed")
    func changingOutOfSight() async {
        await show()
        journey.tab = 2
        await arrives(at: "wishlist", havingSeen: 1)
        journey.tab = 0
        await arrives(at: "home", havingSeen: 2)

        journey.isSignedIn = true
        journey.tab = 1
        await arrives(at: "bag", havingSeen: 2)

        #expect(journey.screens == ["home", "wishlist", "home", "bag"])
    }

    @Test("A screen that changes what it shows in front of the shopper is not viewed a second time")
    func changingInSight() async {
        await show()
        journey.tab = 2
        await arrives(at: "wishlist", havingSeen: 1)

        journey.isSignedIn = true
        await until { journey.showsFaves }
        journey.takesAMoment()
        journey.tab = 1
        await arrives(at: "bag", havingSeen: 1)

        #expect(journey.screens == ["home", "wishlist", "bag"])
    }
}
