import SwiftData
import SwiftUI

/// The task area for one list: header, Add task, Focus Now, Up next and Completed.
struct TaskPanelView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.metrics) private var m
    let list: TaskList
    let lists: [TaskList]

    @State private var isAdding = false
    @State private var editingTaskID: PersistentIdentifier?
    /// The row a dragged task is hovering over (a line is drawn above it), or the space after the last task.
    @State private var dropTargetID: PersistentIdentifier?
    @State private var isTargetingEnd = false
    @AppStorage("completedCollapsed") private var completedCollapsed = false
    @State private var isConfirmingClear = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 8) {
                header
                AddTaskField(isAdding: $isAdding) { title in
                    TaskStore.addTask(titled: title, to: list, in: context)
                }
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if let focus = list.focusTask {
                        FocusCard(task: focus, lists: lists, isEditing: editingTaskID == focus.id) {
                            editingTaskID = $0 ? focus.id : nil
                        } onComplete: {
                            TaskStore.setCompleted(focus, true, in: context)
                        }
                        .draggable(TaskDrag.payload(for: focus)) { DragPreview(title: focus.title) }
                        .modifier(dropTarget(before: focus))
                        let upNext = Array(list.openTasks.dropFirst())
                        VStack(alignment: .leading, spacing: 2) {
                            if !upNext.isEmpty {
                                SectionLabel(text: "Up next").padding(.bottom, 4)
                            }
                            ForEach(upNext) { task in
                                let isEditing = editingTaskID == task.id
                                TaskRow(task: task, lists: lists, isEditing: isEditing) {
                                    editingTaskID = $0 ? task.id : nil
                                }
                                .draggable(TaskDrag.payload(for: task)) { DragPreview(title: task.title) }
                                .modifier(dropTarget(before: task))
                            }
                            // Dropping below the last task puts the dragged task at the end.
                            Color.clear
                                .frame(height: 28)
                                .frame(maxWidth: .infinity)
                                .overlay(alignment: .top) { DropLine().opacity(isTargetingEnd ? 1 : 0) }
                                .dropDestination(for: String.self) { items, _ in
                                    handleDrop(items, before: nil)
                                } isTargeted: { isTargetingEnd = $0 }
                        }
                    } else {
                        EmptyStateView(listName: list.name)
                    }
                }
            }
            .scrollIndicators(.automatic)
            .scrollClipDisabled()

            if !list.completedTasks.isEmpty {
                completedSection
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        #if DEBUG
        .onAppear {
            // Debug-only launch options for previews: -previewEditFocus YES, -previewConfirmClear YES.
            if UserDefaults.standard.bool(forKey: "previewEditFocus") { editingTaskID = list.focusTask?.id }
            if UserDefaults.standard.bool(forKey: "previewConfirmClear") { isConfirmingClear = true }
        }
        #endif
        .alert("Clear completed tasks?", isPresented: $isConfirmingClear) {
            Button("Clear", role: .destructive) {
                withAnimation { TaskStore.clearCompleted(in: list, context: context) }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            let count = list.completedTasks.count
            Text("\(count) completed \(count == 1 ? "task" : "tasks") in \(list.name) will be deleted. This can’t be undone.")
        }
        .background {
            // ⌘N starts a new task, as shown in the design.
            Button("Add task") { isAdding = true }
                .keyboardShortcut("n")
                .opacity(0)
                .allowsHitTesting(false)
        }
    }

    /// Lets a dragged task be dropped just above `task`, with a blue line showing where it will land.
    private func dropTarget(before task: TaskItem) -> DropBeforeModifier {
        DropBeforeModifier(isTargeted: dropTargetID == task.id) { isTargeted in
            if isTargeted {
                dropTargetID = task.id
            } else if dropTargetID == task.id {
                dropTargetID = nil
            }
        } onDrop: { items in
            handleDrop(items, before: task)
        }
    }

    private func handleDrop(_ items: [String], before target: TaskItem?) -> Bool {
        guard let payload = items.first, let dragged = TaskDrag.task(from: payload, in: context) else { return false }
        withAnimation(.easeOut(duration: 0.15)) {
            TaskStore.reorder(dragged, before: target, in: list, context: context)
        }
        dropTargetID = nil
        isTargetingEnd = false
        return true
    }

    private var header: some View {
        HStack {
            Text(list.name)
                .font(.system(size: m.listTitle, weight: .bold))
                .tracking(-0.5)
                .foregroundStyle(Palette.textPrimary)
                .lineLimit(1)
            Spacer()
            if list.isHighlighted {
                HStack(spacing: 4) {
                    Image(systemName: "scope").font(.system(size: 11, weight: .semibold))
                    Text("In menu bar").font(.system(size: 12, weight: .semibold))
                }
                .foregroundStyle(Palette.focus)
                .padding(.horizontal, 8)
                .frame(height: 22)
                .background(Palette.focusSubtle, in: Capsule())
            }
        }
    }

    private var completedSection: some View {
        VStack(alignment: .leading, spacing: 2) {
            Rectangle().fill(Palette.border).frame(height: 1).padding(.bottom, 8)
            HStack(spacing: 6) {
                Button {
                    withAnimation(.easeOut(duration: 0.15)) { completedCollapsed.toggle() }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: completedCollapsed ? "chevron.right" : "chevron.down")
                            .font(.system(size: 11, weight: .semibold))
                            .frame(width: 14)
                        Text("Completed").font(.system(size: 13, weight: .semibold))
                        Spacer()
                        Text("\(list.completedTasks.count)").font(.system(size: 12))
                    }
                    .foregroundStyle(Palette.textSecondary)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Button("Clear") { isConfirmingClear = true }
                .buttonStyle(.plain)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Palette.textSecondary)
                .padding(.horizontal, 8)
                .frame(height: 24)
                .background(Palette.hover, in: RoundedRectangle(cornerRadius: Radius.inner))
                .help("Delete all completed tasks in this list")
            }
            .padding(.horizontal, 8)
            .frame(height: 30)

            if !completedCollapsed {
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(list.completedTasks) { task in
                            HStack(spacing: 10) {
                                CheckCircle(checked: true) {
                                    TaskStore.setCompleted(task, false, in: context)
                                }
                                Text(task.title)
                                    .font(.system(size: m.body))
                                    .strikethrough()
                                    .foregroundStyle(Palette.textTertiary)
                                    .lineLimit(1)
                                Spacer()
                            }
                            .padding(.horizontal, 8)
                            .frame(height: m.taskRow - 4)
                        }
                    }
                }
                .frame(maxHeight: m.isCompact ? 120 : 150)
                .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// "Add task" button that turns into a text field. Return adds the task and keeps the field open.
private struct AddTaskField: View {
    @Environment(\.metrics) private var m
    @Binding var isAdding: Bool
    let onAdd: (String) -> Void
    @State private var title = ""
    @FocusState private var focused: Bool

    var body: some View {
        Group {
            if isAdding {
                HStack(spacing: 8) {
                    Image(systemName: "plus").font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Palette.textSecondary)
                    TextField("Task name", text: $title)
                        .textFieldStyle(.plain)
                        .font(.system(size: m.body))
                        .focused($focused)
                        .onSubmit {
                            if title.trimmingCharacters(in: .whitespaces).isEmpty {
                                stop()
                            } else {
                                onAdd(title)
                                title = ""
                                focused = true
                            }
                        }
                        .onExitCommand { stop() }
                }
                .padding(.horizontal, 8)
                .frame(height: m.isCompact ? 30 : 34)
                .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.element))
                .overlay(RoundedRectangle(cornerRadius: Radius.element).strokeBorder(Palette.accent, lineWidth: 1.5))
                .onAppear { focused = true }
                .onChange(of: focused) { _, isFocused in
                    if !isFocused {
                        if !title.trimmingCharacters(in: .whitespaces).isEmpty { onAdd(title) }
                        stop()
                    }
                }
            } else {
                Button {
                    isAdding = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "plus").font(.system(size: 13, weight: .medium))
                        Text("Add task").font(.system(size: m.body, weight: .medium))
                        Spacer()
                        Text("⌘N").font(.system(size: 12)).tracking(0.3)
                    }
                    .foregroundStyle(Palette.textSecondary)
                    .padding(.horizontal, 8)
                    .frame(height: m.isCompact ? 30 : 34)
                    .background(Palette.hover, in: RoundedRectangle(cornerRadius: Radius.element))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func stop() {
        title = ""
        isAdding = false
    }
}

/// The blue Focus Now card for the top task.
private struct FocusCard: View {
    @Environment(\.modelContext) private var context
    @Environment(\.metrics) private var m
    let task: TaskItem
    let lists: [TaskList]
    let isEditing: Bool
    let setEditing: (Bool) -> Void
    let onComplete: () -> Void

    @State private var draft = ""
    @FocusState private var fieldFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: m.isCompact ? 6 : 10) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "scope").font(.system(size: 11, weight: .semibold))
                    Text("FOCUS NOW").font(.system(size: m.sectionLabel, weight: .semibold)).tracking(0.55)
                }
                .foregroundStyle(.white)
                Spacer()
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Palette.focusMuted)
            }
            HStack(alignment: .top, spacing: 10) {
                CheckCircle(checked: false, size: 20, onBlue: true, action: onComplete)
                    .padding(.top, isEditing ? 5 : 1)
                if isEditing {
                    // Click the title to edit it, like any other task (PRD user flow 3).
                    TextField("Task name", text: $draft, axis: .vertical)
                        .textFieldStyle(.plain)
                        .font(.system(size: m.focusTitle, weight: .semibold))
                        .foregroundStyle(.white)
                        .tint(.white)
                        .lineLimit(1...4)
                        .focused($fieldFocused)
                        .onSubmit { commit() }
                        .onExitCommand { setEditing(false) }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.white.opacity(0.15), in: RoundedRectangle(cornerRadius: Radius.inner))
                        .overlay(RoundedRectangle(cornerRadius: Radius.inner).strokeBorder(Color.white, lineWidth: 1.5))
                        .onAppear {
                            draft = task.title
                            fieldFocused = true
                        }
                        .onChange(of: fieldFocused) { _, focused in
                            if !focused { commit() }
                        }
                } else {
                    Text(task.title)
                        .font(.system(size: m.focusTitle, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(m.isCompact ? 1 : 3)
                        .lineSpacing(2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                        .onTapGesture { setEditing(true) }
                        .help("Click to edit")
                }
            }
        }
        .padding(m.isCompact ? 12 : 14)
        .background(Palette.focus, in: RoundedRectangle(cornerRadius: Radius.container))
        .shadow(color: Palette.shadow, radius: 6, y: 4)
        .contextMenu {
            TaskActionsMenuItems(task: task, lists: lists) { setEditing(true) }
        }
    }

    private func commit() {
        guard isEditing else { return }
        TaskStore.rename(task, to: draft, in: context)
        setEditing(false)
    }
}

/// Shown when a list has no open tasks.
private struct EmptyStateView: View {
    let listName: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.circle")
                .font(.system(size: 24, weight: .medium))
                .foregroundStyle(Palette.focus)
                .frame(width: 48, height: 48)
                .background(Palette.surface, in: Circle())
            Text("All done")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Palette.textPrimary)
            Text("Nothing left in \(listName). Add a task to put it in focus.")
                .font(.system(size: 13))
                .foregroundStyle(Palette.textSecondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 260)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 56)
        .background(Palette.focusSubtle, in: RoundedRectangle(cornerRadius: Radius.container))
    }
}

/// Drop target that shows a blue line above the row while a task is dragged over it.
private struct DropBeforeModifier: ViewModifier {
    let isTargeted: Bool
    let onTargetChange: (Bool) -> Void
    let onDrop: ([String]) -> Bool

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                DropLine()
                    .offset(y: -3)
                    .opacity(isTargeted ? 1 : 0)
            }
            .dropDestination(for: String.self) { items, _ in
                onDrop(items)
            } isTargeted: { onTargetChange($0) }
    }
}

/// The blue line that marks where a dragged task will land.
struct DropLine: View {
    var body: some View {
        HStack(spacing: 0) {
            Circle().strokeBorder(Palette.focus, lineWidth: 2).frame(width: 7, height: 7)
            Rectangle().fill(Palette.focus).frame(height: 2)
        }
        .frame(height: 7)
        .allowsHitTesting(false)
    }
}

/// What follows the pointer while a task is being dragged.
struct DragPreview: View {
    let title: String

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .strokeBorder(Palette.borderEmphasized, lineWidth: 1.5)
                .frame(width: 18, height: 18)
            Text(title)
                .font(.system(size: 14))
                .foregroundStyle(Palette.textPrimary)
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .frame(width: 280, height: 36, alignment: .leading)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.element))
        .overlay(RoundedRectangle(cornerRadius: Radius.element).strokeBorder(Palette.border))
        .shadow(color: Palette.shadow, radius: 8, y: 4)
    }
}
