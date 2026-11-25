import Foundation
import KeyboardShortcuts
import SwiftData
import Testing
@testable import Todo_Focus

struct ShortcutTests {
    @Test func defaultShortcutIsControlOptionT() {
        #expect(KeyboardShortcuts.Name.toggleApp.defaultShortcut == .init(.t, modifiers: [.control, .option]))
    }
}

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

    @Test func createAndRenameList() throws {
        let context = try makeContext()
        TaskStore.ensureDefaultList(in: context)
        let existing = try context.fetch(FetchDescriptor<TaskList>())
        let list = try #require(TaskStore.createList(named: "  Reading  ", after: existing, in: context))
        #expect(list.name == "Reading")
        #expect(list.sortIndex == 1)
        TaskStore.rename(list, to: "Books", in: context)
        #expect(list.name == "Books")
        #expect(TaskStore.createList(named: "   ", after: existing, in: context) == nil)
    }

    @Test func myTasksCannotBeRenamedOrDeleted() throws {
        let context = try makeContext()
        TaskStore.ensureDefaultList(in: context)
        let myTasks = try #require(try context.fetch(FetchDescriptor<TaskList>()).first)
        TaskStore.rename(myTasks, to: "Other", in: context)
        TaskStore.deleteList(myTasks, among: [myTasks], in: context)
        #expect(myTasks.name == "My Tasks")
        #expect(try context.fetch(FetchDescriptor<TaskList>()).count == 1)
    }

    @Test func deletingHighlightedListHighlightsMyTasks() throws {
        let context = try makeContext()
        TaskStore.ensureDefaultList(in: context)
        let myTasks = try #require(try context.fetch(FetchDescriptor<TaskList>()).first)
        let work = try #require(TaskStore.createList(named: "Work", after: [myTasks], in: context))
        TaskStore.highlight(work, among: [myTasks, work], in: context)
        #expect(myTasks.isHighlighted == false)
        TaskStore.deleteList(work, among: [myTasks, work], in: context)
        #expect(myTasks.isHighlighted == true)
    }

    @Test func movingTaskKeepsTargetFocus() throws {
        let context = try makeContext()
        let home = TaskList(name: "Home", sortIndex: 1)
        let work = TaskList(name: "Work", sortIndex: 2)
        context.insert(home)
        context.insert(work)
        TaskStore.addTask(titled: "Work focus", to: work, in: context)
        let task = try #require(TaskStore.addTask(titled: "Move me", to: home, in: context))
        TaskStore.move(task, to: work, in: context)
        #expect(home.tasks.isEmpty)
        #expect(work.focusTask?.title == "Work focus")
        #expect(work.openTasks.last?.title == "Move me")
    }

    @Test func reorderMovesTaskBeforeTarget() throws {
        let context = try makeContext()
        let list = TaskList(name: "Work", sortIndex: 1)
        context.insert(list)
        // addTask puts each new task on top, so the order is C, B, A.
        let a = try #require(TaskStore.addTask(titled: "A", to: list, in: context))
        let b = try #require(TaskStore.addTask(titled: "B", to: list, in: context))
        let c = try #require(TaskStore.addTask(titled: "C", to: list, in: context))
        TaskStore.reorder(a, before: c, in: list, context: context)
        #expect(list.openTasks.map(\.title) == ["A", "C", "B"])
        #expect(list.focusTask === a)
        TaskStore.reorder(a, before: nil, in: list, context: context)
        #expect(list.openTasks.map(\.title) == ["C", "B", "A"])
        TaskStore.reorder(b, before: b, in: list, context: context)
        #expect(list.openTasks.map(\.title) == ["C", "B", "A"])
    }

    @Test func dragPayloadFindsTheTask() throws {
        let context = try makeContext()
        let list = TaskList(name: "Work", sortIndex: 1)
        context.insert(list)
        let task = try #require(TaskStore.addTask(titled: "Drag me", to: list, in: context))
        let payload = TaskDrag.payload(for: task)
        #expect(TaskDrag.task(from: payload, in: context) === task)
        #expect(TaskDrag.task(from: "some other text", in: context) == nil)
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
