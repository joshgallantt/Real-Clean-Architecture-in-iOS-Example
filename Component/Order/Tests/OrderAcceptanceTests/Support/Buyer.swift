import MoneyTestSupport
import Broadcast
import Foundation
import Money
import Order
import OrderData
import OrderDI
import Product
import ProductTestSupport
import Session
import SessionTestSupport

@MainActor
final class Buyer {
    private let directory: URL
    private let sessions: MainBroadcast<Session>
    private let di: OrderDI
    private let store: FakeReluctantOrderStore

    private(set) var orders = Orders()

    init(
        in directory: URL = .newTemporaryDirectory,
        signedInAs userId: Int? = 1,
        theShopTakesPayment outcome: FakePaymentService.Outcome = .succeeds,
        theDiskRefusesTheFirst refusals: Int = 0
    ) {
        self.directory = directory
        self.sessions = MainBroadcast(Self.session(forUserId: userId))
        let store = FakeReluctantOrderStore(refusing: refusals, over: FileOrderStore(directory: directory))
        self.store = store
        self.di = OrderDI(
            getSession: StubGetSessionUseCase(sessions: sessions),
            observeSession: SpyObserveSessionUseCase(sessions: sessions),
            store: store,
            payment: FakePaymentService(outcome),
            retryWritesAfter: [.milliseconds(20), .milliseconds(20)]
        )
    }

    @discardableResult
    func buy(_ lines: OrderLine...) async -> Result<Order, OrderError> {
        let outcome = await di.placeOrderUseCase(lines, attempt: PaymentAttempt())
        await seesTheOrders()
        return outcome
    }

    func signIn(asUserId userId: Int) async {
        sessions.send(Self.session(forUserId: userId))
        await seesTheOrders()
    }

    func signOut() async {
        sessions.send(.guest)
        await seesTheOrders()
    }

    func opensTheApp() async -> Buyer {
        await seesTheOrders()
        return self
    }

    func leaveAndComeBack() async -> Buyer {
        await writesToSettle()
        return await Buyer(in: directory, signedInAs: signedInUserId).opensTheApp()
    }

    func writesToSettle() async {
        await store.untilKept(orders, for: signedInUserId.map(UserID.init(rawValue:)))
    }

    private func seesTheOrders() async {
        for await orders in di.observeOrdersUseCase() {
            self.orders = orders
            break
        }
    }

    private var signedInUserId: Int? {
        guard case .authenticated(let user) = sessions.value else { return nil }
        return user.id.rawValue
    }

    private static func session(forUserId userId: Int?) -> Session {
        guard let userId else { return .guest }
        return .authenticated(
            User(
                id: UserID(rawValue: userId),
                email: Email("shopper@example.com"),
                name: PersonName(first: "Ada", last: nil)
            )
        )
    }
}

extension URL {
    static var newTemporaryDirectory: URL {
        FileManager.default.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
    }
}

func item(_ id: Int, quantity: Int = 1, at price: Decimal) -> OrderLine {
    OrderLine(productId: pid(id), quantity: quantity, pricePaid: usd(price))
}

func aDiskThatCannotBeWrittenToSaysSo() async -> Bool {
    let blocked = URL.newTemporaryDirectory
    guard (try? Data().write(to: blocked)) != nil else { return false }
    do {
        try await FileOrderStore(directory: blocked).setOrders(Orders(), for: UserID(rawValue: 1))
        return false
    } catch {
        return true
    }
}
