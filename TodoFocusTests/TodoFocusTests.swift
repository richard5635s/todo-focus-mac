import Foundation
import SwiftData
import Testing
@testable import Todo_Focus

struct MenuBarTitleTests {
    @Test func shortTitleIsUnchanged() {
        #expect(MenuBarTitle.text(for: "Pay rent") == "Pay rent")
    }

    @Test func exactly28CharactersIsUnchanged() {
        let title = String(repeating: "a", count: 28)
        #expect(MenuBarTitle.text(for: title) == title)
    }

    @Test func longTitleIsCutAt28WithEllipsis() {
        #expect(MenuBarTitle.text(for: "Reply to Dana about the venue contract") == "Reply to Dana about the venu…")
    }

    @Test func noTaskShowsAllDone() {
        #expect(MenuBarTitle.text(for: nil) == "All done")
        #expect(MenuBarTitle.text(for: "   ") == "All done")
    }
}

@MainActor
struct TaskStoreTests {
    private func makeContext() throws -> ModelContext {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: TaskList.self, TaskItem.self, configurations: config)
        return ModelContext(container)
    }

    @Test func createsMyTasksOnce() throws {
        let context = try makeContext()
        TaskStore.ensureDefaultList(in: context)
        TaskStore.ensureDefaultList(in: context)
        let lists = try context.fetch(FetchDescriptor<TaskList>())
        #expect(lists.count == 1)
        #expect(lists.first?.name == "My Tasks")
        #expect(lists.first?.isHighlighted == true)
    }

    @Test func newestTaskBecomesFocus() throws {
        let context = try makeContext()
        let list = TaskList(name: "Work", sortIndex: 1)
        context.insert(list)
        TaskStore.addTask(titled: "First", to: list, in: context)
        TaskStore.addTask(titled: "Second", to: list, in: context)
        #expect(list.focusTask?.title == "Second")
    }

    @Test func completingMovesToCompletedAndUncheckingBringsBack() throws {
        let context = try makeContext()
        let list = TaskList(name: "Work", sortIndex: 1)
        context.insert(list)
        let task = try #require(TaskStore.addTask(titled: "Ship it", to: list, in: context))
        TaskStore.setCompleted(task, true, in: context)
        #expect(list.openTasks.isEmpty)
        #expect(list.completedTasks.count == 1)
        TaskStore.setCompleted(task, false, in: context)
        #expect(list.openTasks.count == 1)
    }

    @Test func clearCompletedDeletesOnlyCompleted() throws {
        let context = try makeContext()
        let list = TaskList(name: "Work", sortIndex: 1)
        context.insert(list)
        let done = try #require(TaskStore.addTask(titled: "Done", to: list, in: context))
        TaskStore.addTask(titled: "Open", to: list, in: context)
        TaskStore.setCompleted(done, true, in: context)
        TaskStore.clearCompleted(in: list, context: context)
        #expect(try context.fetch(FetchDescriptor<TaskItem>()).map(\.title) == ["Open"])
    }

    @Test func deletingListDeletesItsTasks() throws {
        let context = try makeContext()
        let list = TaskList(name: "Work", sortIndex: 1)
        context.insert(list)
        TaskStore.addTask(titled: "A", to: list, in: context)
        TaskStore.addTask(titled: "B", to: list, in: context)
        context.delete(list)
        try context.save()
        #expect(try context.fetch(FetchDescriptor<TaskItem>()).isEmpty)
    }
}
