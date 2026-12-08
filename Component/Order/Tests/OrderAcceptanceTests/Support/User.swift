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
final class User {
    private let sessions: MainBroadcast<Session>
    private let di: OrderDI
    private let store: InMemoryOrderStore

    private(set) var orders = Orders()

    convenience init() {
        self.init(keepingIn: InMemoryOrderStore(), session: Self.session(forUserId: 1), theShopTakesPayment: .succeeds)
    }

    convenience init(signedInAs userId: Int?) {
        self.init(
            keepingIn: InMemoryOrderStore(),
            session: Self.session(forUserId: userId),
            theShopTakesPayment: .succeeds
        )
    }

    convenience init(theShopTakesPayment outcome: FakePaymentService.Outcome) {
        self.init(keepingIn: InMemoryOrderStore(), session: Self.session(forUserId: 1), theShopTakesPayment: outcome)
    }

    private init(
        keepingIn store: InMemoryOrderStore,
        session: Session,
        theShopTakesPayment outcome: FakePaymentService.Outcome
    ) {
        self.sessions = MainBroadcast(session)
        self.store = store
        self.di = OrderDI(
            checkSession: StubCheckSessionUseCase(sessions: sessions),
            observeSession: SpyObserveSessionUseCase(sessions: sessions),
            store: store,
            payment: FakePaymentService(outcome)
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
        await User(keepingIn: store, session: sessions.value, theShopTakesPayment: .succeeds).opensTheApp()
    }

    private func seesTheOrders() async {
        for await orders in di.observeOrdersUseCase() {
            self.orders = orders
            break
        }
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
