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
    @AppStorage("completedCollapsed") private var completedCollapsed = false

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
                        FocusCard(task: focus) {
                            TaskStore.setCompleted(focus, true, in: context)
                        }
                        let upNext = Array(list.openTasks.dropFirst())
                        if !upNext.isEmpty {
                            VStack(alignment: .leading, spacing: 2) {
                                SectionLabel(text: "Up next").padding(.bottom, 4)
                                ForEach(upNext) { task in
                                    TaskRow(task: task, lists: lists, isEditing: editingTaskID == task.id) {
                                        editingTaskID = $0 ? task.id : nil
                                    }
                                }
                            }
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
        .background {
            // ⌘N starts a new task, as shown in the design.
            Button("Add task") { isAdding = true }
                .keyboardShortcut("n")
                .opacity(0)
                .allowsHitTesting(false)
        }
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
                Button("Clear") {
                    withAnimation { TaskStore.clearCompleted(in: list, context: context) }
                }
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
    @Environment(\.metrics) private var m
    let task: TaskItem
    let onComplete: () -> Void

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
                    .padding(.top, 1)
                Text(task.title)
                    .font(.system(size: m.focusTitle, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(m.isCompact ? 1 : 3)
                    .lineSpacing(2)
                Spacer(minLength: 0)
            }
        }
        .padding(m.isCompact ? 12 : 14)
        .background(Palette.focus, in: RoundedRectangle(cornerRadius: Radius.container))
        .shadow(color: Palette.shadow, radius: 6, y: 4)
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
