public import Foundation
public import Session
public import StockAlert

public struct FileStockAlertStore: StockAlertStore {
    private let directory: URL
    private let legacyDirectory: URL

    public init(
        directory: URL = FileStockAlertStore.defaultDirectory,
        legacyDirectory: URL = FileStockAlertStore.defaultLegacyDirectory
    ) {
        self.directory = directory
        self.legacyDirectory = legacyDirectory
    }

    public static var defaultDirectory: URL {
        applicationSupport.appending(path: "Waitlist", directoryHint: .isDirectory)
    }

    public static var defaultLegacyDirectory: URL {
        applicationSupport.appending(path: "StockAlerts", directoryHint: .isDirectory)
    }

    private static var applicationSupport: URL {
        FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask)
            .first ?? URL.temporaryDirectory
    }

    public func getItems(for owner: UserID?) -> [StockAlert] {
        guard let key = Self.filename(for: owner) else { return [] }
        if let items = readFile(forUserKey: key) {
            return items
        }
        return migrateLegacyItems(forUserKey: key)
    }

    public func setItems(_ items: [StockAlert], for owner: UserID?) async throws {
        guard let key = Self.filename(for: owner) else { return }
        let dtos = items.map(StockAlertDTO.init(from:))
        let directory = self.directory
        let url = url(for: key, in: directory)

        try await Task.detached(priority: .utility) {
            try Self.write(dtos, to: url, in: directory)
        }.value
    }

    private func readFile(forUserKey userKey: String) -> [StockAlert]? {
        guard
            let data = try? Data(contentsOf: url(for: userKey, in: directory)),
            let dtos = try? JSONDecoder().decode([StockAlertDTO].self, from: data)
        else {
            return nil
        }
        return dtos.map { $0.toDomain() }
    }

    private func migrateLegacyItems(forUserKey userKey: String) -> [StockAlert] {
        let legacyURL = url(for: userKey, in: legacyDirectory)
        guard
            let data = try? Data(contentsOf: legacyURL),
            let legacy = try? JSONDecoder().decode([LegacyStockAlertDTO].self, from: data)
        else {
            return []
        }
        let items = legacy.map { $0.toDomain() }

        if (try? Self.write(items.map(StockAlertDTO.init(from:)), to: url(for: userKey, in: directory), in: directory)) != nil {
            try? FileManager.default.removeItem(at: legacyURL)
        }
        return items
    }

    private static func write(_ dtos: [StockAlertDTO], to url: URL, in directory: URL) throws {
        let data = try JSONEncoder().encode(dtos)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try data.write(to: url, options: .atomic)
    }

    private func url(for userKey: String, in directory: URL) -> URL {
        directory.appending(path: "\(userKey).json", directoryHint: .notDirectory)
    }

    private static func filename(for owner: UserID?) -> String? {
        owner.map { String($0.rawValue) }
    }
}
