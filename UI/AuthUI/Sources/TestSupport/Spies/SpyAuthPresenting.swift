public import AuthUI

@MainActor
public final class SpyAuthPresenting: AuthPresenting {
    public var signsIn = false
    public private(set) var timesAsked = 0
    public private(set) var screens: [String] = []

    public var onShown: (() -> Void)?

    private let onSignIn: () -> Void

    public var wasAsked: Bool { timesAsked > 0 }

    public init(onSignIn: @escaping () -> Void) {
        self.onSignIn = onSignIn
    }

    public func show(_ prompt: AuthenticationPrompt, on screen: String) async -> Bool {
        timesAsked += 1
        screens.append(screen)
        onShown?()
        if signsIn { onSignIn() }
        return signsIn
    }
}
