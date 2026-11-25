import Foundation
import SwiftData

/// A single task inside a list.
@Model
final class TaskItem {
    var title: String
    var isCompleted: Bool
    /// Position among the list's open tasks. Lower comes first.
    var sortIndex: Int
    var createdAt: Date
    var completedAt: Date?
    var list: TaskList?

    init(title: String, sortIndex: Int, list: TaskList? = nil) {
        self.title = title
        self.isCompleted = false
        self.sortIndex = sortIndex
        self.createdAt = .now
        self.list = list
    }

    func setCompleted(_ completed: Bool) {
        isCompleted = completed
        completedAt = completed ? .now : nil
    }
}
