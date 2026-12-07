public import SwiftUI

@MainActor
/// Martin, *Clean Architecture* (2017), Ch. 11 — Dependency Inversion Principle; Fowler, *PoEAA*
/// (2002) — Separated Interface: a feature asks for the effect it wants without depending on
/// whatever presents it.
public protocol SheetPresenting: AnyObject {
    func present<Content: View>(on screen: String, onDismiss: (() -> Void)?, @ViewBuilder content: () -> Content)

    func dismiss()
}

public extension SheetPresenting {
    func present<Content: View>(on screen: String, @ViewBuilder content: () -> Content) {
        present(on: screen, onDismiss: nil, content: content)
    }
}
