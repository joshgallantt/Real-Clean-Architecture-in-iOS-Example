import Tracking
import Foundation
import ProductTestSupport
import Testing
import Product
@testable import ProductActionsUI

@MainActor
@Suite("Putting something in the bag")
struct PuttingSomethingInTheBagTests {
    @Test("The user taps the bag and it is in their bag, with somewhere to go and see it")
    func addsToBag() async {
        let user = User(.ordinary(id: 1), signedIn: true)

        await user.bagButton().didTap(in: .screen("product_details"))

        #expect(user.bagContains == [pid(1)])
        #expect(user.snackbarTitles == ["In the Bag"])
    }

    @Test("The user sees the count on the button follow what is in the bag")
    func theCountFollows() async {
        let user = User(.ordinary(id: 1), signedIn: true)
        let button = await user.bagButton()

        button.didTap(in: .screen("product_details"))
        button.didTap(in: .screen("product_details"))

        #expect(button.quantity == 2)
    }

    @Test("The user can never put in the bag something the shop cannot supply")
    func neverAddsWhatCannotBeSupplied() async {
        let user = User(.soldOut(id: 1), signedIn: true)

        await user.bagButton().didTap(in: .screen("product_details"))

        #expect(user.bagContains.isEmpty)
        #expect(user.snackbarTitles.isEmpty)
    }
}
