import Observation

@MainActor
public func until(_ condition: @escaping @MainActor () -> Bool) async {
    for await isMet in Observations(condition) where isMet {
        return
    }
}
