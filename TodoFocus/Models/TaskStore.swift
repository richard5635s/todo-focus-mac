import Foundation
import SwiftData

/// Shared actions on lists and tasks, used by the window and the menu bar.
@MainActor
enum TaskStore {
    /// Makes sure the built-in "My Tasks" list exists, and that one list is highlighted.
    static func ensureDefaultList(in context: ModelContext) {
        let lists = (try? context.fetch(FetchDescriptor<TaskList>())) ?? []
        if !lists.contains(where: \.isDefault) {
            context.insert(TaskList(name: TaskList.defaultName, sortIndex: 0, isDefault: true,
                                    isHighlighted: !lists.contains(where: \.isHighlighted)))
        }
        try? context.save()
    }

    /// The list whose top task appears in the menu bar.
    static func highlightedList(from lists: [TaskList]) -> TaskList? {
        lists.first(where: \.isHighlighted) ?? lists.first(where: \.isDefault)
    }

    /// Adds a task at the top of the list, so it becomes the Focus Now task (PRD user flow 2).
    @discardableResult
    static func addTask(titled title: String, to list: TaskList, in context: ModelContext) -> TaskItem? {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let topIndex = (list.openTasks.first?.sortIndex ?? 1) - 1
        let task = TaskItem(title: trimmed, sortIndex: topIndex, list: list)
        context.insert(task)
        try? context.save()
        return task
    }

    static func setCompleted(_ task: TaskItem, _ completed: Bool, in context: ModelContext) {
        task.setCompleted(completed)
        if !completed, let list = task.list {
            // An unchecked task goes back to the end of the open tasks.
            task.sortIndex = (list.openTasks.filter { $0 !== task }.last?.sortIndex ?? -1) + 1
        }
        try? context.save()
    }

    /// Deletes every completed task in the list (the Completed section's "Clear").
    static func clearCompleted(in list: TaskList, context: ModelContext) {
        list.completedTasks.forEach(context.delete)
        try? context.save()
    }

    /// Makes `list` the one shown in the menu bar.
    static func highlight(_ list: TaskList, among lists: [TaskList], in context: ModelContext) {
        lists.forEach { $0.isHighlighted = ($0 === list) }
        try? context.save()
    }

    // MARK: Lists

    /// Creates a list at the end of the sidebar.
    @discardableResult
    static func createList(named name: String, after lists: [TaskList], in context: ModelContext) -> TaskList? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let list = TaskList(name: trimmed, sortIndex: (lists.map(\.sortIndex).max() ?? 0) + 1)
        context.insert(list)
        try? context.save()
        return list
    }

    /// Renames a list. "My Tasks" can't be renamed.
    static func rename(_ list: TaskList, to name: String, in context: ModelContext) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !list.isDefault, !trimmed.isEmpty else { return }
        list.name = trimmed
        try? context.save()
    }

    /// Deletes a list and all its tasks. "My Tasks" can't be deleted.
    /// If the deleted list was shown in the menu bar, "My Tasks" takes over.
    static func deleteList(_ list: TaskList, among lists: [TaskList], in context: ModelContext) {
        guard !list.isDefault else { return }
        if list.isHighlighted, let fallback = lists.first(where: \.isDefault) {
            fallback.isHighlighted = true
        }
        context.delete(list)
        try? context.save()
    }

    // MARK: Tasks

    static func rename(_ task: TaskItem, to title: String, in context: ModelContext) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        task.title = trimmed
        try? context.save()
    }

    static func delete(_ task: TaskItem, in context: ModelContext) {
        context.delete(task)
        try? context.save()
    }

    /// Moves a task to the end of another list's open tasks, so it doesn't take over that list's focus.
    static func move(_ task: TaskItem, to list: TaskList, in context: ModelContext) {
        guard task.list !== list else { return }
        task.sortIndex = (list.openTasks.last?.sortIndex ?? -1) + 1
        task.list = list
        try? context.save()
    }
}
