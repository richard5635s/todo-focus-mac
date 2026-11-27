import AppKit
import SwiftUI

extension View {
    /// Puts the cursor in a text field as soon as it appears, so one click (or ⌘N) is enough to type.
    ///
    /// Setting focus inside `onAppear` doesn't work on macOS: the field isn't in the window yet,
    /// so the request is dropped. Waiting one moment fixes that. With `caretAtEnd`, the cursor
    /// goes after the existing text instead of selecting all of it.
    func focusOnAppear(_ focused: FocusState<Bool>.Binding, caretAtEnd: Bool = false) -> some View {
        task {
            try? await Task.sleep(for: .milliseconds(1))
            focused.wrappedValue = true
            guard caretAtEnd else { return }
            try? await Task.sleep(for: .milliseconds(1))
            let editor = NSApp.windows
                .compactMap { $0.firstResponder as? NSTextView }
                .first { $0.isFieldEditor }
            editor?.moveToEndOfDocument(nil)
        }
    }
}
