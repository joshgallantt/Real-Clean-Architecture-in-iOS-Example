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
import TestClock

@MainActor
final class User {
    private let sessions: MainBroadcast<Session>
    private let di: OrderDI
    private let store: FakeReluctantOrderStore
    private let clock: TestClock
    private let retryWait: Duration
    private var retriesToWaitFor: Int

    private(set) var orders = Orders()

    convenience init() {
        self.init(
            keepingIn: FakeReluctantOrderStore(refusing: 0),
            session: Self.session(forUserId: 1),
            theShopTakesPayment: .succeeds,
            retriesToWaitFor: 0
        )
    }

    convenience init(signedInAs userId: Int?) {
        self.init(
            keepingIn: FakeReluctantOrderStore(refusing: 0),
            session: Self.session(forUserId: userId),
            theShopTakesPayment: .succeeds,
            retriesToWaitFor: 0
        )
    }

    convenience init(theShopTakesPayment outcome: FakePaymentService.Outcome) {
        self.init(
            keepingIn: FakeReluctantOrderStore(refusing: 0),
            session: Self.session(forUserId: 1),
            theShopTakesPayment: outcome,
            retriesToWaitFor: 0
        )
    }

    convenience init(theDiskRefusesTheFirst refusals: Int) {
        self.init(
            keepingIn: FakeReluctantOrderStore(refusing: refusals),
            session: Self.session(forUserId: 1),
            theShopTakesPayment: .succeeds,
            retriesToWaitFor: refusals
        )
    }

    private init(
        keepingIn store: FakeReluctantOrderStore,
        session: Session,
        theShopTakesPayment outcome: FakePaymentService.Outcome,
        retriesToWaitFor: Int
    ) {
        let retryWait: Duration = .seconds(1)
        let clock = TestClock()
        self.clock = clock
        self.retryWait = retryWait
        self.retriesToWaitFor = retriesToWaitFor
        self.sessions = MainBroadcast(session)
        self.store = store
        self.di = OrderDI(
            getSession: StubGetSessionUseCase(sessions: sessions),
            observeSession: SpyObserveSessionUseCase(sessions: sessions),
            store: store,
            payment: FakePaymentService(outcome),
            retryWritesAfter: [retryWait, retryWait],
            clock: clock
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

    func opensTheApp() async -> User {
        await seesTheOrders()
        return self
    }

    func leaveAndComeBack() async -> User {
        await writesToSettle()
        return await User(
            keepingIn: store,
            session: sessions.value,
            theShopTakesPayment: .succeeds,
            retriesToWaitFor: 0
        ).opensTheApp()
    }

    func writesToSettle() async {
        while retriesToWaitFor > 0 {
            await clock.sleepBegins()
            await clock.advance(by: retryWait)
            retriesToWaitFor -= 1
        }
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
            .init(
                id: UserID(rawValue: userId),
                email: Email("shopper@example.com"),
                name: PersonName(first: "Ada", last: nil)
            )
        )
    }
}

func item(_ id: Int, quantity: Int = 1, at price: Decimal) -> OrderLine {
    OrderLine(productId: pid(id), quantity: quantity, pricePaid: usd(price))
}
