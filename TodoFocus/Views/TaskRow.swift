import SwiftData
import SwiftUI

/// One open task in "Up next". Click the title to edit it; hover to show the "⋯" menu.
struct TaskRow: View {
    @Environment(\.modelContext) private var context
    @Environment(\.metrics) private var m
    let task: TaskItem
    let lists: [TaskList]
    let isEditing: Bool
    let setEditing: (Bool) -> Void

    @State private var isHovering = false
    @State private var draft = ""
    @FocusState private var fieldFocused: Bool

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "line.3.horizontal")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(Palette.textSecondary)
                .frame(width: 10)
                .opacity(isHovering && !isEditing ? 1 : 0)

            CheckCircle(checked: false) {
                TaskStore.setCompleted(task, true, in: context)
            }

            if isEditing {
                TextField("Task name", text: $draft)
                    .textFieldStyle(.plain)
                    .font(.system(size: m.body))
                    .focused($fieldFocused)
                    .onSubmit { commit() }
                    .onExitCommand { setEditing(false) }
                    .onAppear {
                        draft = task.title
                        fieldFocused = true
                    }
                    .onChange(of: fieldFocused) { _, focused in
                        if !focused { commit() }
                    }
            } else {
                Text(task.title)
                    .font(.system(size: m.body))
                    .foregroundStyle(Palette.textPrimary)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                    .onTapGesture { setEditing(true) }
            }
        }
        .padding(.leading, 2)
        .padding(.trailing, 4)
        .frame(height: m.taskRow)
        // The "⋯" button floats over the row on hover, so it doesn't take space from the title.
        .overlay(alignment: .trailing) {
            if isHovering && !isEditing {
                moreMenu.padding(.trailing, 4)
            }
        }
        .background(
            RoundedRectangle(cornerRadius: Radius.element)
                .fill(isEditing ? Palette.surface : (isHovering ? Palette.hover : .clear))
        )
        .overlay(
            RoundedRectangle(cornerRadius: Radius.element)
                .strokeBorder(Palette.accent, lineWidth: isEditing ? 1.5 : 0)
        )
        .onHover { isHovering = $0 }
    }

    private var moreMenu: some View {
        Menu {
            TaskActionsMenuItems(task: task, lists: lists) { setEditing(true) }
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Palette.textPrimary)
                .frame(width: 28, height: 28)
                .background(Palette.accentMuted, in: RoundedRectangle(cornerRadius: Radius.inner))
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
        .help("More")
    }

    private func commit() {
        guard isEditing else { return }
        TaskStore.rename(task, to: draft, in: context)
        setEditing(false)
    }
}

/// Edit, Move to list and Delete task. Used by the "⋯" menu on task rows and
/// by right-clicking the Focus Now card.
struct TaskActionsMenuItems: View {
    @Environment(\.modelContext) private var context
    let task: TaskItem
    let lists: [TaskList]
    let onEdit: () -> Void

    var body: some View {
        Button("Edit", systemImage: "pencil", action: onEdit)
            .keyboardShortcut("e")
        Menu("Move to list", systemImage: "arrow.left.arrow.right") {
            ForEach(lists.filter { $0.id != task.list?.id }) { list in
                Button(list.name) { TaskStore.move(task, to: list, in: context) }
            }
        }
        Divider()
        Button("Delete task", systemImage: "trash", role: .destructive) {
            TaskStore.delete(task, in: context)
        }
        .keyboardShortcut(.delete)
    }
}
