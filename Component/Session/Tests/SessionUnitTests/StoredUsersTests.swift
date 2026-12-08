import Foundation
import Testing
import SessionData

@Suite("The accounts kept on a device")
struct StoredUsersTests {
    private let keptByAnEarlierVersion = Data("""
    {"ada@example.com":{"id":7,"email":"Ada@Example.com","firstName":"Ada","lastName":"Lovelace","passwordHash":"abc"}}
    """.utf8)

    @Test("Accounts kept by an earlier version are still found")
    func readsWhatWasKept() throws {
        let users = try StoredUsers(data: keptByAnEarlierVersion)

        let ada = try #require(users.find(email: "ada@example.com"))
        #expect(ada.id == 7)
        #expect(ada.email == "Ada@Example.com")
        #expect(ada.firstName == "Ada")
        #expect(ada.lastName == "Lovelace")
        #expect(ada.passwordHash == "abc")
    }

    @Test("An account is found however its email is capitalised")
    func findsWhateverTheCase() throws {
        let users = try StoredUsers(data: keptByAnEarlierVersion)

        #expect(users.find(email: "ADA@example.COM")?.id == 7)
    }

    @Test("An account is filed under its email in lower case, as one JSON object")
    func writesTheSameShape() throws {
        let grace = StoredUser(id: 9, email: "Grace@Example.com", firstName: "Grace", lastName: "", passwordHash: "def")

        let written = try StoredUsers().saving(grace).data()

        let object = try #require(try JSONSerialization.jsonObject(with: written) as? [String: [String: AnyHashable]])
        #expect(object == [
            "grace@example.com": [
                "id": 9,
                "email": "Grace@Example.com",
                "firstName": "Grace",
                "lastName": "",
                "passwordHash": "def"
            ]
        ])
    }

    @Test("Saving an account again replaces it rather than adding another")
    func savingAgainReplaces() throws {
        let first = StoredUser(id: 9, email: "grace@example.com", firstName: "Grace", lastName: "", passwordHash: "old")
        let second = StoredUser(id: 9, email: "GRACE@example.com", firstName: "Grace", lastName: "", passwordHash: "new")

        let users = StoredUsers().saving(first).saving(second)

        #expect(users.find(email: "grace@example.com")?.passwordHash == "new")
    }

    @Test("What cannot be read as accounts is refused rather than read as none")
    func refusesWhatItCannotRead() {
        #expect(throws: DecodingError.self) {
            try StoredUsers(data: Data("[]".utf8))
        }
    }
}
