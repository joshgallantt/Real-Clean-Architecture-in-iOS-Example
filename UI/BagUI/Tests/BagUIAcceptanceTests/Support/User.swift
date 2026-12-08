import BagTestSupport
import SettingsTestSupport
import TrackingTestSupport
@testable import BagUITestSupport
@testable import BagUI

@MainActor
final class User {
    let bagScreen: BagScreenViewModel

    convenience init(shop: FakeShop) {
        self.init(shop: shop, navigation: SpyBagNavigation(), settings: StubObserveSettingUseCase(turnedOff: []))
    }

    convenience init(shop: FakeShop, navigation: SpyBagNavigation) {
        self.init(shop: shop, navigation: navigation, settings: StubObserveSettingUseCase(turnedOff: []))
    }

    convenience init(shop: FakeShop, settings: StubObserveSettingUseCase) {
        self.init(shop: shop, navigation: SpyBagNavigation(), settings: settings)
    }

    private init(shop: FakeShop, navigation: SpyBagNavigation, settings: StubObserveSettingUseCase) {
        bagScreen = BagScreenViewModel(
            navigation: navigation,
            observeBag: shop.observeBag,
            setBagItem: shop.setBagItem,
            checkBag: shop.checkBag,
            observeSetting: settings,
            trackScreenView: SpyTrackScreenViewUseCase(),
            trackElementView: SpyTrackElementViewUseCase(),
            trackElementInteraction: SpyTrackElementInteractionUseCase(),
            trackEvent: SpyTrackEventUseCase()
        )
    }
}
