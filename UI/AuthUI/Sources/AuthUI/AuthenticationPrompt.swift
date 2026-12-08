public struct AuthenticationPrompt: Equatable, Sendable {
    public let title: String
    public let message: String
    public let icon: String

    public init(
        title: String,
        message: String,
        icon: String
    ) {
        self.title = title
        self.message = message
        self.icon = icon
    }

    public static let `default` = AuthenticationPrompt(
        title: "Account Required",
        message: "Sign in to carry on",
        icon: "lock.shield.fill"
    )
}
