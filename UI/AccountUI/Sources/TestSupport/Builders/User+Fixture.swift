import Foundation
import Session

extension User {
    static func fixture(id: Int = 1, first: String = "Ada") -> User {
        User(
            id: UserID(rawValue: id),
            email: Email("\(first.lowercased())@example.com"),
            name: PersonName(first: first, last: nil)
        )
    }
}
