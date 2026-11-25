import Foundation

/// The text shown in the macOS menu bar.
enum MenuBarTitle {
    /// Longest task title shown before it is cut off (PRD: "Menu bar item").
    static let characterLimit = 28
    static let emptyText = "All done"

    /// Returns the focus task's title cut to 28 characters with "…",
    /// or "All done" when there is no open task.
    static func text(for taskTitle: String?) -> String {
        guard let title = taskTitle?.trimmingCharacters(in: .whitespacesAndNewlines), !title.isEmpty else {
            return emptyText
        }
        guard title.count > characterLimit else { return title }
        return String(title.prefix(characterLimit)) + "…"
    }
}
