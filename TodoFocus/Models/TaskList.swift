import Foundation
import SwiftData

/// A to-do list, such as "My Tasks" or "Work".
@Model
final class TaskList {
    var name: String
    /// Position in the sidebar. Lower comes first.
    var sortIndex: Int
    var createdAt: Date
    /// The built-in "My Tasks" list. It can't be renamed or deleted.
    var isDefault: Bool
    /// Whether this list's top task is shown in the macOS menu bar.
    var isHighlighted: Bool

    /// Deleting a list deletes all of its tasks (PRD: "List actions").
    @Relationship(deleteRule: .cascade, inverse: \TaskItem.list)
    var tasks: [TaskItem] = []

    init(name: String, sortIndex: Int, isDefault: Bool = false, isHighlighted: Bool = false) {
        self.name = name
        self.sortIndex = sortIndex
        self.createdAt = .now
        self.isDefault = isDefault
        self.isHighlighted = isHighlighted
    }

    static let defaultName = "My Tasks"

    /// Open tasks in display order. The first one is the Focus Now task.
    var openTasks: [TaskItem] {
        tasks.filter { !$0.isCompleted }.sorted { $0.sortIndex < $1.sortIndex }
    }

    /// Completed tasks, most recently completed first.
    var completedTasks: [TaskItem] {
        tasks.filter(\.isCompleted).sorted { ($0.completedAt ?? .distantPast) > ($1.completedAt ?? .distantPast) }
    }

    /// The task shown on the Focus Now card and in the menu bar.
    var focusTask: TaskItem? { openTasks.first }
}
