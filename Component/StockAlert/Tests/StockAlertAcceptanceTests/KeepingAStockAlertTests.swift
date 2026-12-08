import Foundation
import ProductTestSupport
import Testing
import Product
import StockAlert

@MainActor
@Suite("Keeping a stock alert")
struct KeepingAStockAlertTests {
    @Test("The user keeps their alert on something that comes back — it is only shown as back")
    func keepsItsAlertWhenBack() async {
        let user = User(signedInAs: 1)
        await user.setAlert(productId: 1)

        user.theShopSells(inStock(1))

        #expect(await user.shownAsBack() == [pid(1)])
        #expect(user.stockAlerts.contains(productId: pid(1)))
    }

    @Test("The user is waiting again on something that sells out again, without being asked to set the alert twice")
    func sellsOutAgain() async {
        let user = User(signedInAs: 1)
        await user.setAlert(productId: 1)
        user.theShopSells(inStock(1))
        #expect(await user.shownAsBack() == [pid(1)])

        user.theShopSells(soldOut(1))

        #expect(await user.shownAsSoldOut() == [pid(1)])
        #expect(await user.shownAsBack() == [])
    }

    @Test("The user who turns the alert off stops being shown it, back or not")
    func turningItOff() async {
        let user = User(signedInAs: 1)
        await user.setAlert(productId: 1)
        user.theShopSells(inStock(1))

        await user.clearAlert(productId: 1)

        #expect(await user.shownAsSoldOut() == [])
        #expect(await user.shownAsBack() == [])
        #expect(user.stockAlerts.isEmpty)
    }

    @Test("The user sees the bell follow the alert, not the shelf")
    func theBellFollowsTheAlert() async {
        let user = User(signedInAs: 1)
        await user.watchTheBell(onProductId: 1)
        user.theShopSells(inStock(1))

        await user.setAlert(productId: 1)
        #expect(user.bellIsOn[pid(1)] == true)

        await user.clearAlert(productId: 1)
        #expect(user.bellIsOn[pid(1)] == false)
    }
}
