public struct SnackbarUIDI {
    public let presenter: SnackbarPresenter

    @MainActor
    public init(clock: any Clock<Duration>) {
        self.presenter = SnackbarPresenter(clock: clock)
    }
}
