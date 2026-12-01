import AuthUI

@MainActor
/// Answers the prompt the way the shopper would, and records having been asked.
/// `signsIn` is what they do when the prompt appears.
///
/// A spy rather than a stub, because being asked is the thing the tests using it
/// assert about.
public final class SpyAuthPresenting: AuthPresenting {
    /// What the shopper does when asked.
    public var signsIn = false
    public private(set) var timesAsked = 0
    public private(set) var screens: [String] = []

    /// Runs whenever the prompt is shown, signed in or not.
    public var onShown: (() -> Void)?

    /// Runs only when they sign in — for the caller that has to make the thing
    /// they were blocked on start succeeding.
    private let onSignIn: () -> Void

    public var wasAsked: Bool { timesAsked > 0 }

    public init(onSignIn: @escaping () -> Void = {}) {
        self.onSignIn = onSignIn
    }

    public func callAsFunction(_ prompt: AuthenticationPrompt, on screen: String) async -> Bool {
        timesAsked += 1
        screens.append(screen)
        onShown?()
        if signsIn { onSignIn() }
        return signsIn
    }
}
