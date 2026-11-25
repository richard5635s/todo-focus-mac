import AppKit
import SwiftData
import SwiftUI

/// The text in the macOS menu bar: the focus task, or "All done".
struct MenuBarLabel: View {
    @Query private var lists: [TaskList]
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        let focus = TaskStore.highlightedList(from: lists)?.focusTask
        Label(MenuBarTitle.text(for: focus?.title), systemImage: "scope")
            .labelStyle(.titleAndIcon)
            .onAppear {
                // The menu bar label lives as long as the app, so it hands openWindow
                // to the shortcut and Dock handlers for reopening a closed window.
                WindowToggler.shared.openMainWindow = { openWindow(id: "main") }
            }
    }
}

/// The dropdown that opens when the menu bar item is clicked (PRD: "Menu bar item").
struct MenuBarContent: View {
    @Environment(\.modelContext) private var context
    @Query private var lists: [TaskList]

    var body: some View {
        let list = TaskStore.highlightedList(from: lists)
        if let focus = list?.focusTask {
            Text(focus.title)
            Button("Complete task") {
                TaskStore.setCompleted(focus, true, in: context)
            }
        } else {
            Text(MenuBarTitle.emptyText)
        }
        Divider()
        Button("Quit Todo Focus") {
            NSApp.terminate(nil)
        }
        .keyboardShortcut("q")
    }
}
