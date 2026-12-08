import Foundation
import OrderData
import ProductData
import ProductDI
import SessionData

@MainActor
struct StandIns {
    private let asked: [String]

    init() {
        #if DEBUG
        asked = ProcessInfo.processInfo.arguments
        #else
        asked = []
        #endif
    }

    func catalog() -> Catalog {
        if asked.contains("catalog=fixed") {
            return Catalog(ProductDI(client: FixedProductClient()))
        }
        if asked.contains("catalog=down") {
            return Catalog(ProductDI(client: UnreachableProductClient()))
        }
        return Demo.isOn ? Demo.shopThatChangesItsMind() : .live()
    }

    func data() -> DataAssembler {
        let vault = KeychainSessionVault(service: "com.example.cleanshop")
        if asked.contains("storage=empty") {
            vault.remove()
            for key in UserDefaults.standard.dictionaryRepresentation().keys {
                UserDefaults.standard.removeObject(forKey: key)
            }
        }
        return DataAssembler(
            vault: vault,
            payment: FakePaymentService(asked.contains("payment=declines") ? .declines : .succeeds)
        )
    }
}
