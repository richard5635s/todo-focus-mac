import SwiftData
import SwiftUI

/// The main window: lists in the sidebar, the selected list's tasks on the right.
/// This is a first working skeleton; the full Wonder design is still to be built.
struct ContentView: View {
    @Query(sort: \TaskList.sortIndex) private var lists: [TaskList]
    @State private var selection: TaskList.ID?

    var body: some View {
        NavigationSplitView {
            List(lists, selection: $selection) { list in
                HStack {
                    Image(systemName: list.isDefault ? "lock" : "list.bullet")
                    Text(list.name)
                    Spacer()
                    if list.isHighlighted {
                        Image(systemName: "scope").foregroundStyle(.tint)
                    } else if !list.openTasks.isEmpty {
                        Text("\(list.openTasks.count)").foregroundStyle(.secondary)
                    }
                }
            }
            .navigationSplitViewColumnWidth(168)
        } detail: {
            if let list = lists.first(where: { $0.id == selection }) ?? lists.first {
                TaskListView(list: list)
            } else {
                ContentUnavailableView("No list", systemImage: "list.bullet")
            }
        }
        .onAppear {
            if selection == nil { selection = lists.first?.id }
        }
    }
}

/// The task area: Add task, Focus Now, Up next and Completed.
struct TaskListView: View {
    @Environment(\.modelContext) private var context
    @Query private var allLists: [TaskList]
    let list: TaskList
    @State private var newTaskTitle = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(list.name).font(.title2.bold())
                Spacer()
                if list.isHighlighted {
                    Label("In menu bar", systemImage: "scope")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.tint)
                } else {
                    Button("Show in menu bar") {
                        TaskStore.highlight(list, among: allLists, in: context)
                    }
                }
            }

            TextField("Add task", text: $newTaskTitle)
                .textFieldStyle(.roundedBorder)
                .onSubmit {
                    TaskStore.addTask(titled: newTaskTitle, to: list, in: context)
                    newTaskTitle = ""
                }

            if let focus = list.focusTask {
                GroupBox("Focus now") {
                    taskRow(focus)
                }
                if list.openTasks.count > 1 {
                    Text("Up next").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                    ForEach(list.openTasks.dropFirst()) { taskRow($0) }
                }
            } else {
                ContentUnavailableView("All done", systemImage: "checkmark.circle",
                                       description: Text("Nothing left in \(list.name). Add a task to put it in focus."))
            }

            Spacer(minLength: 0)

            if !list.completedTasks.isEmpty {
                Divider()
                HStack {
                    Text("Completed").font(.callout.weight(.semibold)).foregroundStyle(.secondary)
                    Spacer()
                    Text("\(list.completedTasks.count)").foregroundStyle(.secondary)
                    Button("Clear") { TaskStore.clearCompleted(in: list, context: context) }
                }
                ForEach(list.completedTasks) { taskRow($0) }
            }
        }
        .padding(16)
    }

    private func taskRow(_ task: TaskItem) -> some View {
        Toggle(isOn: Binding(
            get: { task.isCompleted },
            set: { TaskStore.setCompleted(task, $0, in: context) }
        )) {
            Text(task.title)
                .strikethrough(task.isCompleted)
                .foregroundStyle(task.isCompleted ? .secondary : .primary)
        }
        .toggleStyle(.checkbox)
    }
}
