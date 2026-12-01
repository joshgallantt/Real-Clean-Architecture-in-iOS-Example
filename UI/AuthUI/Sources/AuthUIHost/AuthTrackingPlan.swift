/// The tracking plan for signing in: its screen, every element it reports and the way in it
/// offers, named once.
///
/// The sheet is not a screen: it is opened over one, and reports from there. It is two elements,
/// not one, because a shopper who opens it to log in and leaves to create an account has seen
/// something else. Reporting both as `auth` would make the switch invisible.
///
/// Evans, *Domain-Driven Design* (2003), Ch. 2 — Ubiquitous Language: the names are the ones a
/// report is read in, and changing one splits that report in two. They change here or nowhere.
enum AuthTrackingPlan {
    static let welcome = "welcome"

    static func sheet(for mode: AuthMode) -> String {
        switch mode {
        case .logIn: "auth_log_in"
        case .createAccount: "auth_create_account"
        }
    }

    static let logIn = "log_in"
    static let createAccount = "create_account"
    static let continueAsGuest = "continue_as_guest"

    static func submit(for mode: AuthMode) -> String {
        switch mode {
        case .logIn: "log_in_submit"
        case .createAccount: "create_account_submit"
        }
    }

    /// The way from one mode to the other, named for where it goes.
    static func switchMode(to mode: AuthMode) -> String {
        switch mode {
        case .logIn: "switch_to_log_in"
        case .createAccount: "switch_to_create_account"
        }
    }

    /// Seen whenever a submit comes back refused. Against `submit`, it is the rate at which
    /// shoppers are told no.
    static let error = "auth_error"

    /// How a shopper gets in through this sheet, in the report's spelling. One way today; the day
    /// there is a passkey, it is a second case here and the sheet says which.
    enum Method: String {
        case email
    }
}
