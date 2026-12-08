import SwiftUI
import SessionDI
import Tracking
import TrackingDI

@MainActor
final class CompositionRoot {
    static let shared = CompositionRoot(standIns: StandIns())

    let data: DataAssembler
    let domain: DomainAssembler
    let presentation: PresentationAssembler

    convenience init(standIns: StandIns) {
        let data = standIns.data()
        self.init(catalog: standIns.catalog(), data: data)
    }

    init(catalog: Catalog, data: DataAssembler) {
        let domain = DomainAssembler(data: data, catalog: catalog)

        self.data = data
        self.domain = domain
        self.presentation = PresentationAssembler(domain: domain, clock: data.clock)
    }

    func makeMainViewModel() -> MainViewModel {
        MainViewModel(
            checkSession: domain.session.checkSessionUseCase,
            requestTrackingConsent: domain.tracking.requestTrackingConsentUseCase,
            clock: data.clock
        )
    }
}
