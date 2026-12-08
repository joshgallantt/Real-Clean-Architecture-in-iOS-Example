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
    @Test("The user taps the bell and the ask is recorded, not just acknowledged")
    func recordsTheAsk() async {
        let user = User(.fixture(id: 1, availability: .outOfStock))
        let bell = await user.stockAlertButton()

        bell.didTap(in: .screen("product_details"))
        await bell.inFlight?.value

        #expect(user.waitingFor == [pid(1)])
        #expect(user.snackbarTitles == ["You're on the List"])
    }

    @Test("The user sees on the bell whether they have asked, so they are not left guessing")
    func theBellShowsTheAsk() async {
        let user = User(.fixture(id: 1, availability: .outOfStock))
        let bell = await user.stockAlertButton()

        #expect(bell.isWaiting == false)

        bell.didTap(in: .screen("product_details"))
        await bell.inFlight?.value
        await until { bell.isWaiting }

        #expect(bell.isWaiting == true)
    }

    @Test("The user who taps the bell again is changing their mind, and it stops")
    func changesTheirMind() async {
        let user = User(.fixture(id: 1, availability: .outOfStock))
        let bell = await user.stockAlertButton()

        bell.didTap(in: .screen("product_details"))
        await bell.inFlight?.value
        await until { bell.isWaiting }
        bell.didTap(in: .screen("product_details"))
        await bell.inFlight?.value
        await until { !bell.isWaiting }

        #expect(user.waitingFor.isEmpty)
        #expect(bell.isWaiting == false)
        #expect(user.snackbarTitles == ["You're on the List", "Off the List"])
    }

    @Test("The user who taps the bell a second time before the first is answered has not changed their mind, so they stay on the list")
    func tappingAgainBeforeTheAnswer() async {
        let user = User(.fixture(id: 1, availability: .outOfStock))
        let bell = await user.stockAlertButton()

        bell.didTap(in: .screen("product_details"))
        bell.didTap(in: .screen("product_details"))
        await bell.inFlight?.value
        await until { bell.isWaiting }

        #expect(user.waitingFor == [pid(1)])
        #expect(bell.isWaiting == true)
        #expect(user.snackbarTitles == ["You're on the List"])
    }

    @Test("The user who taps the bell as a guest is asked to sign in, because there is nowhere to tell them otherwise")
    func guestIsAskedToSignIn() async {
        let user = User(.fixture(id: 1, availability: .outOfStock), signedIn: false)
        let bell = await user.stockAlertButton()

        bell.didTap(in: .screen("product_details"))
        await bell.inFlight?.value

        #expect(user.wasAskedToSignIn)
        #expect(user.waitingFor.isEmpty)
        #expect(user.snackbarTitles.isEmpty)
    }

    @Test("The user who dismisses the sign-in sheet as a guest is not left thinking they will be told")
    func guestWhoWalksAwayIsNotPromisedAnything() async {
        let user = User(.fixture(id: 1, availability: .outOfStock), signedIn: false)
        let bell = await user.stockAlertButton()

        bell.didTap(in: .screen("product_details"))
        await bell.inFlight?.value

        #expect(bell.isWaiting == false)
        #expect(user.snackbarTitles.isEmpty)
    }
}
