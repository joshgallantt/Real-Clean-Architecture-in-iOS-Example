import Testing
import Tracking
import TrackingData

@MainActor
@Suite("What a shopper sees and does is reported as it happened, in order, with where")
struct WatchingAShopperTests {
    private let beauty = TrackingContext.List(id: "home_carousel_beauty", name: "Beauty")

    @Test("The user looks at a carousel and the report says which cards they saw, in order")
    func aCarouselSeen() {
        let user = User(hasSaid: .granted, andWillSay: .granted)

        user.views("home")
        for (index, id) in [1, 2, 3].enumerated() { user.sees(card: id, at: index, in: beauty, on: "home") }

        #expect(user.events.map(\.name) == ["screen_view", "view_item_list", "view_item_list", "view_item_list"])
        #expect(user.events[0].parameters["screen_name"] == "home")
        #expect(user.events.dropFirst().map { $0.items[0]["index"] } == ["0", "1", "2"])
    }

    @Test("The user who scrolls away from a card and back to it is reported seeing it both times")
    func scrollingBack() {
        let user = User(hasSaid: .granted, andWillSay: .granted)

        user.sees(card: 1, at: 0, in: beauty, on: "home")
        user.sees(card: 1, at: 0, in: beauty, on: "home")

        #expect(user.events.map(\.name) == ["view_item_list", "view_item_list"])
    }

    @Test("The user who sees a card and then taps it is reported as seeing, then tapping, at the same place")
    func seenThenTapped() {
        let user = User(hasSaid: .granted, andWillSay: .granted)

        user.sees(card: 1, at: 2, in: beauty, on: "home")
        user.taps(card: 1, at: 2, in: beauty, on: "home")

        #expect(user.events.map(\.name) == ["view_item_list", "select_item"])
        #expect(user.events[1].items[0]["index"] == "2")
    }
}
