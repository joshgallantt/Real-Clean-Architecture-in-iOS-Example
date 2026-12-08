import Foundation
import Tracking
import TrackingData
import TrackingDI
import TrackingTestSupport

@MainActor
final class User {
    private let firebase = SpyFirebaseClient()
    private let di: TrackingDI

    init(hasSaid status: TrackingConsentStatus, andWillSay answer: TrackingConsentStatus) {
        di = TrackingDI(
            firebase: firebase,
            mParticle: SpyMParticleClient(),
            logger: SpyLoggerClient(),
            consent: StubTrackingConsentSource(status: status, answer: answer)
        )
    }

    func views(_ screen: String) {
        di.trackScreenViewUseCase(screen)
    }

    func sees(card id: Int, at index: Int, in list: TrackingContext.List, on screen: String) {
        di.trackElementViewUseCase("product", about: [anItem(id, price: 9.99, quantity: 1)], in: .list(screen, list, index: index))
    }

    func taps(card id: Int, at index: Int, in list: TrackingContext.List, on screen: String) {
        di.trackElementInteractionUseCase("product", about: [anItem(id, price: 9.99, quantity: 1)], in: .list(screen, list, index: index))
    }

    func taps(_ name: String, on screen: String) {
        di.trackElementInteractionUseCase(name, about: [], in: .screen(screen))
    }

    func isAskedAboutTracking() async {
        await di.requestTrackingConsentUseCase()
    }

    var events: [FirebaseEventDTO] { firebase.events }
}
