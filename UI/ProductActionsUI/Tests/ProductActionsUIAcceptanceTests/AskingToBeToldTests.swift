import Tracking
import Foundation
import ProductTestSupport
import TestClock
import Testing
import Product
@testable import ProductActionsUI

@MainActor
@Suite("Asking to be told when something is back")
struct AskingToBeToldTests {
    @Test("A shopper taps the bell and the ask is recorded, not just acknowledged")
    func recordsTheAsk() async {
        let shown = AProduct(.fixture(id: 1, availability: .outOfStock))
        let bell = await shown.stockAlertButton()

        bell.didTap(in: .screen("product_details"))
        await bell.inFlight?.value

        #expect(shown.waitingFor == [pid(1)])
        #expect(shown.snackbarTitles == ["You're on the List"])
    }

    @Test("The bell shows whether they have asked, so they are not left guessing")
    func theBellShowsTheAsk() async {
        let shown = AProduct(.fixture(id: 1, availability: .outOfStock))
        let bell = await shown.stockAlertButton()

        #expect(bell.isWaiting == false)

        bell.didTap(in: .screen("product_details"))
        await bell.inFlight?.value
        await until { bell.isWaiting }

        #expect(bell.isWaiting == true)
    }

    @Test("Tapping it again is changing their mind, and it stops")
    func changesTheirMind() async {
        let shown = AProduct(.fixture(id: 1, availability: .outOfStock))
        let bell = await shown.stockAlertButton()

        bell.didTap(in: .screen("product_details"))
        await bell.inFlight?.value
        await until { bell.isWaiting }
        bell.didTap(in: .screen("product_details"))
        await bell.inFlight?.value
        await until { !bell.isWaiting }

        #expect(shown.waitingFor.isEmpty)
        #expect(bell.isWaiting == false)
        #expect(shown.snackbarTitles == ["You're on the List", "Off the List"])
    }

    @Test("A second tap before the first is answered is not a change of mind, so they stay on the list")
    func tappingAgainBeforeTheAnswer() async {
        let shown = AProduct(.fixture(id: 1, availability: .outOfStock))
        let bell = await shown.stockAlertButton()

        bell.didTap(in: .screen("product_details"))
        bell.didTap(in: .screen("product_details"))
        await bell.inFlight?.value
        await until { bell.isWaiting }

        #expect(shown.waitingFor == [pid(1)])
        #expect(bell.isWaiting == true)
        #expect(shown.snackbarTitles == ["You're on the List"])
    }

    @Test("A guest is asked to sign in, because there is nowhere to tell them otherwise")
    func guestIsAskedToSignIn() async {
        let shown = AProduct(.fixture(id: 1, availability: .outOfStock), signedIn: false)
        let bell = await shown.stockAlertButton()

        bell.didTap(in: .screen("product_details"))
        await bell.inFlight?.value

        #expect(shown.wasAskedToSignIn)
        #expect(shown.waitingFor.isEmpty)
        #expect(shown.snackbarTitles.isEmpty)
    }

    @Test("A guest who dismisses the sheet is not left thinking they will be told")
    func guestWhoWalksAwayIsNotPromisedAnything() async {
        let shown = AProduct(.fixture(id: 1, availability: .outOfStock), signedIn: false)
        let bell = await shown.stockAlertButton()

        bell.didTap(in: .screen("product_details"))
        await bell.inFlight?.value

        #expect(bell.isWaiting == false)
        #expect(shown.snackbarTitles.isEmpty)
    }
}
