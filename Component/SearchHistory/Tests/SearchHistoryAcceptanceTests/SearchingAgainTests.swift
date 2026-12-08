import Foundation
import Testing

@MainActor
@Suite("Coming back to a search")
struct SearchingAgainTests {
    @Test("The user who has searched for nothing yet is offered nothing")
    func nothingSearchedYet() {
        #expect(User.guest().recentSearches.isEmpty)
    }

    @Test("The user finds their recent searches waiting for them, most recent first")
    func recentSearchesAreRemembered() {
        let user = User.guest()

        user.search(for: "mascara")
        user.search(for: "red dress")

        #expect(user.recentSearches == ["red dress", "mascara"])
    }

    @Test("The user who runs the same search again moves it back to the top rather than repeating it")
    func repeatedSearch() {
        let user = User.guest()

        user.search(for: "mascara")
        user.search(for: "sofa")
        user.search(for: "MASCARA")

        #expect(user.recentSearches == ["MASCARA", "sofa"])
    }

    @Test("The user who types spaces either side of a search has not made a different search")
    func surroundingSpaceIsNotASearch() {
        let user = User.guest()

        user.search(for: "sofa")
        user.search(for: "  sofa  ")

        #expect(user.recentSearches == ["sofa"])
    }

    @Test("The user who searches for words that only differ inside has made different searches")
    func differentWordsAreDifferentSearches() {
        let user = User.guest()

        user.search(for: "sofa")
        user.search(for: "sofas")

        #expect(user.recentSearches == ["sofas", "sofa"])
    }

    @Test("The user who taps search with nothing typed leaves the recent searches alone")
    func blankSearch() {
        let user = User.guest()
        user.search(for: "mascara")

        user.search(for: "  ")
        user.search(for: "")

        #expect(user.recentSearches == ["mascara"])
    }

    @Test("The user keeps only the last ten searches, however many they run")
    func onlyTheLastTen() {
        let user = User.guest()

        for i in 1...15 {
            user.search(for: "search \(i)")
        }

        #expect(user.recentSearches.count == 10)
        #expect(user.recentSearches.first == "search 15")
        #expect(user.recentSearches.last == "search 6")
    }

    @Test("The user who clears their searches has none left, and the next search starts a fresh list")
    func clearing() {
        let user = User.guest()
        user.search(for: "mascara")

        user.clearHistory()

        #expect(user.recentSearches.isEmpty)

        user.search(for: "sofa")
        #expect(user.recentSearches == ["sofa"])
    }

    @Test("The user still has their recent searches on their next visit")
    func survivesLeaving() {
        let user = User.guest()
        user.search(for: "mascara")
        user.search(for: "sofa")

        #expect(user.leaveAndComeBack().recentSearches == ["sofa", "mascara"])
    }
}
