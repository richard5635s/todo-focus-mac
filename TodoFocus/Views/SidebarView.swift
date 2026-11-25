import SwiftData
import SwiftUI

/// The lists sidebar, with "Create new list" pinned to the bottom.
struct SidebarView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.metrics) private var m
    let lists: [TaskList]
    @Binding var selectedListID: PersistentIdentifier?

    @State private var renamingListID: PersistentIdentifier?
    @State private var isCreating = false
    @State private var listPendingDeletion: TaskList?
    /// The list a dragged task is hovering over.
    @State private var dropTargetListID: PersistentIdentifier?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 2) {
                SectionLabel(text: "Lists")
                    .padding(.top, 4)
                    .padding(.bottom, 6)
                ForEach(lists) { list in
                    if renamingListID == list.id {
                        ListNameField(initialName: list.name) { name in
                            if let name { TaskStore.rename(list, to: name, in: context) }
                            renamingListID = nil
                        }
                    } else {
                        row(for: list)
                    }
                }
                if isCreating {
                    ListNameField(initialName: "") { name in
                        if let name, let list = TaskStore.createList(named: name, after: lists, in: context) {
                            selectedListID = list.id
                        }
                        isCreating = false
                    }
                    Text("Press Return to create, Esc to cancel")
                        .font(.system(size: 11))
                        .foregroundStyle(Palette.textTertiary)
                        .padding(.horizontal, 8)
                        .padding(.top, 4)
                }
            }
            Spacer(minLength: 12)
            createButton
        }
        .padding(10)
        .frame(width: m.sidebarWidth)
        .frame(maxHeight: .infinity)
        .background(Palette.muted)
        .alert(
            "Delete “\(listPendingDeletion?.name ?? "")”?",
            isPresented: Binding(get: { listPendingDeletion != nil }, set: { if !$0 { listPendingDeletion = nil } }),
            presenting: listPendingDeletion
        ) { list in
            Button("Delete", role: .destructive) {
                if selectedListID == list.id { selectedListID = nil }
                TaskStore.deleteList(list, among: lists, in: context)
            }
            Button("Cancel", role: .cancel) {}
        } message: { _ in
            Text("This list and all its tasks, including completed ones, will be deleted. This can’t be undone.")
        }
    }

    private func row(for list: TaskList) -> some View {
        let isSelected = list.id == (selectedListID ?? lists.first(where: \.isDefault)?.id)
        return HStack(spacing: 8) {
            Image(systemName: list.isDefault ? "lock" : "list.bullet")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Palette.textSecondary)
                .frame(width: 14)
            Text(list.name)
                .font(.system(size: m.body, weight: isSelected ? .semibold : .regular))
                .foregroundStyle(Palette.textPrimary)
                .lineLimit(1)
            Spacer(minLength: 4)
            if list.isHighlighted {
                Image(systemName: "scope")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Palette.focus)
                    .help("Shown in the menu bar")
            } else if !list.openTasks.isEmpty {
                Text("\(list.openTasks.count)")
                    .font(.system(size: 12))
                    .foregroundStyle(Palette.textSecondary)
            }
        }
        .padding(.horizontal, 8)
        .frame(height: m.sidebarRow)
        .background(isSelected ? Palette.accentMuted : .clear, in: RoundedRectangle(cornerRadius: Radius.element))
        .overlay(
            // Outline the list while a task is dragged over it.
            RoundedRectangle(cornerRadius: Radius.element)
                .strokeBorder(Palette.focus, lineWidth: 2)
                .background(Palette.focusSubtle.opacity(0.6), in: RoundedRectangle(cornerRadius: Radius.element))
                .opacity(dropTargetListID == list.id ? 1 : 0)
                .allowsHitTesting(false)
        )
        .contentShape(Rectangle())
        .onTapGesture { selectedListID = list.id }
        .dropDestination(for: String.self) { items, _ in
            dropTargetListID = nil
            guard let payload = items.first, let task = TaskDrag.task(from: payload, in: context),
                  task.list !== list else { return false }
            withAnimation(.easeOut(duration: 0.15)) {
                TaskStore.move(task, to: list, in: context)
            }
            return true
        } isTargeted: { isTargeted in
            if isTargeted {
                dropTargetListID = list.id
            } else if dropTargetListID == list.id {
                dropTargetListID = nil
            }
        }
        .contextMenu {
            if !list.isDefault {
                Button("Rename", systemImage: "pencil") { renamingListID = list.id }
            }
            Button("Show in menu bar", systemImage: "scope") {
                TaskStore.highlight(list, among: lists, in: context)
            }
            .disabled(list.isHighlighted)
            if !list.isDefault {
                Divider()
                Button("Delete list", systemImage: "trash", role: .destructive) {
                    listPendingDeletion = list
                }
            }
        }
    }

    private var createButton: some View {
        Button {
            isCreating = true
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus").font(.system(size: 12, weight: .medium))
                Text("Create new list").font(.system(size: m.isCompact ? 12 : 13, weight: .medium)).lineLimit(1).fixedSize()
                Spacer()
            }
            .foregroundStyle(Palette.textSecondary)
            .padding(.horizontal, 8)
            .frame(height: m.sidebarRow)
            .overlay(
                RoundedRectangle(cornerRadius: Radius.element)
                    .strokeBorder(Palette.borderEmphasized, style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Inline text field for naming a new list or renaming one.
/// Calls `onDone` with the name on Return, or nil on Esc.
private struct ListNameField: View {
    @Environment(\.metrics) private var m
    let initialName: String
    let onDone: (String?) -> Void
    @State private var name = ""
    @FocusState private var focused: Bool
    @State private var finished = false

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "list.bullet")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Palette.textSecondary)
                .frame(width: 14)
            TextField("List name", text: $name)
                .textFieldStyle(.plain)
                .font(.system(size: m.body))
                .focused($focused)
                .onSubmit { finish(name) }
                .onExitCommand { finish(nil) }
        }
        .padding(.horizontal, 8)
        .frame(height: m.sidebarRow)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.element))
        .overlay(RoundedRectangle(cornerRadius: Radius.element).strokeBorder(Palette.accent, lineWidth: 1.5))
        .onAppear {
            name = initialName
            focused = true
        }
        .onChange(of: focused) { _, isFocused in
            if !isFocused { finish(name) }
        }
    }

    private func finish(_ value: String?) {
        guard !finished else { return }
        finished = true
        let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        onDone(trimmed.isEmpty ? nil : trimmed)
    }
}
