import Testing
import SearchHistoryData
import Session

@Suite("Where a search history is filed")
struct SearchHistoryKeyTests {
    @Test("A guest's searches are filed under the name they always were")
    func guest() {
        #expect(SearchHistoryKey(for: .guest).name == "searchHistory.guest")
    }

    @Test("A signed-in shopper's searches are filed under their id")
    func signedIn() {
        let session = Session.authenticated(
            .init(id: UserID(rawValue: 42), email: Email("ada@example.com"), name: PersonName(first: "Ada", last: nil))
        )

        #expect(SearchHistoryKey(for: session).name == "searchHistory.42")
    }
}
