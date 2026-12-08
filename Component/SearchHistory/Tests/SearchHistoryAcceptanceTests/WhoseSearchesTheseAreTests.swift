import Foundation
import Testing

@MainActor
@Suite("Whose searches these are")
struct WhoseSearchesTheseAreTests {
    @Test("The user who is a guest has their searches remembered, no account needed")
    func guestsAreRemembered() {
        let user = User.guest()

        user.search(for: "mascara")

        #expect(user.recentSearches == ["mascara"])
    }

    @Test("The user who signs in sees their own searches, not the ones made before")
    func signingInSwapsTheHistory() {
        let user = User.guest()
        user.search(for: "mascara")

        user.signIn(asUserId: 42)

        #expect(user.recentSearches.isEmpty)

        user.search(for: "sofa")
        #expect(user.recentSearches == ["sofa"])
    }

    @Test("The user who signs out gets the guest's searches back")
    func signingOutRestoresTheGuestHistory() {
        let user = User.guest()
        user.search(for: "mascara")
        user.signIn(asUserId: 42)
        user.search(for: "sofa")

        user.signOut()

        #expect(user.recentSearches == ["mascara"])
    }

    @Test("The user does not see another user's searches")
    func searchesAreNotShared() {
        let user = User(signedInAs: 1)
        user.search(for: "mascara")

        user.signIn(asUserId: 2)
        user.search(for: "sofa")

        #expect(user.recentSearches == ["sofa"])

        user.signIn(asUserId: 1)
        #expect(user.recentSearches == ["mascara"])
    }
}
