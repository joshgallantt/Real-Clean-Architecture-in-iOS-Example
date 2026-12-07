public import SwiftUI

private struct SheetHostModifier: ViewModifier {
    @Bindable var presenter: SheetPresenter

    func body(content: Content) -> some View {
        content
            .sheet(item: $presenter.presentation, onDismiss: presenter.sheetDidDismiss) { presentation in
                presentation.content
            }
    }
}

public extension View {
    func sheetHost(_ presenter: SheetPresenter) -> some View {
        modifier(SheetHostModifier(presenter: presenter))
    }
}
