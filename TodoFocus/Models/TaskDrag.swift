import Foundation
import SwiftData

/// What a dragged task carries: a text payload that names the task, so it can be
/// dropped on another row (reorder) or on a list in the sidebar (move).
enum TaskDrag {
    private static let prefix = "todofocus-task:"

    static func payload(for task: TaskItem) -> String {
        guard let data = try? JSONEncoder().encode(task.persistentModelID) else { return "" }
        return prefix + data.base64EncodedString()
    }

    /// The task a payload refers to, or nil for anything else (for example text dragged from another app).
    @MainActor
    static func task(from payload: String, in context: ModelContext) -> TaskItem? {
        guard payload.hasPrefix(prefix),
              let data = Data(base64Encoded: String(payload.dropFirst(prefix.count))),
              let id = try? JSONDecoder().decode(PersistentIdentifier.self, from: data) else { return nil }
        return context.model(for: id) as? TaskItem
    }
}

extension TaskStore {
    /// Puts `task` just before `target` in `list`'s open tasks, or at the end when `target` is nil.
    /// Dropping before the Focus Now task makes the dragged task the new focus.
    static func reorder(_ task: TaskItem, before target: TaskItem?, in list: TaskList, context: ModelContext) {
        guard task !== target else { return }
        if task.isCompleted { task.setCompleted(false) }
        var ordered = list.openTasks.filter { $0 !== task }
        let index = target.flatMap { t in ordered.firstIndex { $0 === t } } ?? ordered.endIndex
        ordered.insert(task, at: index)
        task.list = list
        for (position, item) in ordered.enumerated() {
            item.sortIndex = position
        }
        try? context.save()
    }
}
