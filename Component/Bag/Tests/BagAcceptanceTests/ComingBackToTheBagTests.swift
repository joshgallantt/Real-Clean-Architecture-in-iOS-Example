import MoneyTestSupport
import Foundation
import ProductTestSupport
import Testing
import Bag
import Money

@MainActor
@Suite("Coming back to the bag", .timeLimit(.minutes(1)))
struct ComingBackToTheBagTests {
    @Test("The user still has their bag, and it is still worth the same, when they come back")
    func bagSurvivesLeaving() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)
        await user.choose(productId: 2, atPrice: 49.99)

        let returning = await user.leaveAndComeBack()

        #expect(returning.bag.items.map(\.id) == [pid(2), pid(1)])
        #expect(returning.bag.total == usd(59.98))
    }

    @Test("The user comes back to a bag that totals to exactly what it totalled before")
    func totalSurvivesStorage() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)
        await user.choose(productId: 2, atPrice: 0.07)
        await user.changeQuantity(ofProductId: 2, to: 3)

        let returning = await user.leaveAndComeBack()

        #expect(returning.bag.total == usd(10.20))
    }

    @Test("The user who makes a burst of changes comes back to the bag they actually left")
    func lastChangeWins() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 1)
        await user.choose(productId: 2, atPrice: 2)
        await user.remove(productId: 1)
        await user.changeQuantity(ofProductId: 2, to: 4)

        let returning = await user.leaveAndComeBack()

        #expect(returning.bag.items.map(\.id) == [pid(2)])
        #expect(returning.bag.total == usd(8))
    }

    @Test("The user who signs in swaps the guest's bag for their own")
    func signingInSwapsTheBag() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)

        await user.signIn(asUserId: 42)

        #expect(user.bag.isEmpty)

        await user.choose(productId: 9, atPrice: 5)
        #expect(user.bag.total == usd(5))
    }

    @Test("The user who signs out gets their guest bag back, not the one they just had")
    func signingOutRestoresTheGuestBag() async {
        let user = User()
        await user.choose(productId: 1, atPrice: 9.99)
        await user.writesToSettle()

        await user.signIn(asUserId: 42)
        await user.choose(productId: 9, atPrice: 5)
        await user.writesToSettle()
        await user.signOut()

        #expect(user.bag.items.map(\.id) == [pid(1)])
        #expect(user.bag.total == usd(9.99))
    }

    @Test("The user never finds another user's bag mixed with theirs, because each is filed under who it belongs to")
    func bagsAreKeptApart() async {
        let first = User(signedInAs: 1)
        await first.choose(productId: 1, atPrice: 1)
        await first.writesToSettle()

        await first.signIn(asUserId: 2)
        await first.choose(productId: 2, atPrice: 2)
        await first.writesToSettle()

        await first.signIn(asUserId: 1)
        #expect(first.bag.items.map(\.id) == [pid(1)])

        await first.signIn(asUserId: 2)
        #expect(first.bag.items.map(\.id) == [pid(2)])
    }

    @Test("The user whose bag was left by an older build has it put right on the way in, not trusted as it is")
    func repairsWhatItIsHanded() async throws {
        let directory = URL.newTemporaryDirectory
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try """
        {
          "items": [
            { "productId": 1, "quantity": 1, "lastKnownPriceMinorUnits": 500,
              "currencyCode": "USD", "dateAdded": 100 },
            { "productId": 2, "quantity": 0, "lastKnownPriceMinorUnits": 500,
              "currencyCode": "USD", "dateAdded": 200 },
            { "productId": 1, "quantity": 1, "lastKnownPriceMinorUnits": 500,
              "currencyCode": "USD", "dateAdded": 300 },
            { "productId": 3, "quantity": 2, "lastKnownPriceMinorUnits": 500,
              "currencyCode": "USD", "dateAdded": 400 }
          ],
          "pendingChanges": []
        }
        """.write(to: directory.appending(path: "guest.json"), atomically: true, encoding: .utf8)

        let user = await User(in: directory).opensTheApp()

        #expect(user.bag.items.map(\.id) == [pid(3), pid(1)])
        #expect(user.bag.quantity(of: pid(1)) == 2)
        #expect(user.bag.total == usd(20))
    }

    @Test("The user whose bag was left by a build that kept what the shop had changed still opens it, with every line")
    func opensABagThatStillListsChanges() async throws {
        let directory = URL.newTemporaryDirectory
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try """
        {
          "items": [
            { "productId": 1, "quantity": 2, "lastKnownPriceMinorUnits": 999,
              "currencyCode": "USD", "dateAdded": 100 }
          ],
          "pendingChanges": [
            { "kind": "priceWentUp", "productId": 1, "fromMinorUnits": 799, "toMinorUnits": 999,
              "currencyCode": "USD" },
            { "kind": "outOfStock", "productId": 2 },
            { "kind": "theShopMovedHouse", "productId": 1 }
          ]
        }
        """.write(to: directory.appending(path: "guest.json"), atomically: true, encoding: .utf8)

        let user = await User(in: directory).opensTheApp()

        #expect(user.bag.items.map(\.id) == [pid(1)])
        #expect(user.bag.total == usd(19.98))
    }

    @Test("The user keeps a bag that could not be written at first, once the disk allows it")
    func aFailedWriteIsTriedAgain() async {
        let user = User(theDiskRefusesTheFirst: 2)

        await user.choose(productId: 1, atPrice: 9.99)
        let returning = await user.leaveAndComeBack()

        #expect(returning.bag.items.map(\.id) == [pid(1)])
    }

    @Test("The user whose bag cannot be written to disk is not left with a write that kept quiet")
    func aFailedWriteIsReported() async {
        #expect(await aDiskThatCannotBeWrittenToSaysSo())
    }
}
