public import Foundation
public import Settings

public struct StoredSettings: Sendable {
    public let settings: Settings

    public init(settings: Settings) {
        self.settings = settings
    }

    public init(data: Data) throws {
        settings = try JSONDecoder().decode(SettingsDTO.self, from: data).toDomain()
    }

    public func data() throws -> Data {
        try JSONEncoder().encode(SettingsDTO(settings: settings))
    }
}
