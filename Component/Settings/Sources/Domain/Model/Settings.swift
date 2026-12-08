public struct Settings: Equatable, Sendable {
    private let values: [SettingKey: Bool]

    public init(_ chosen: [SettingKey: Bool]) {
        values = SettingKey.allCases.reduce(into: [:]) { values, key in
            values[key] = chosen[key] ?? key.defaultValue
        }
    }

    public func value(for key: SettingKey) -> Bool {
        values[key] ?? key.defaultValue
    }

    public func setting(_ key: SettingKey, to isOn: Bool) -> Settings {
        var chosen = values
        chosen[key] = isOn
        return Settings(chosen)
    }
}
