import SwiftData
import SwiftUI

@main
struct TodoFocusApp: App {
    /// One store shared by the window, the menu bar item and Settings. Data stays on this Mac.
    private let container: ModelContainer

    init() {
        do {
            container = try ModelContainer(for: TaskList.self, TaskItem.self)
        } catch {
            fatalError("Could not open the task database: \(error)")
        }
        TaskStore.ensureDefaultList(in: container.mainContext)
    }

    var body: some Scene {
        Window("Todo Focus", id: "main") {
            ContentView()
        }
        .defaultSize(width: 520, height: 640)
        .modelContainer(container)

        MenuBarExtra {
            MenuBarContent()
                .modelContainer(container)
        } label: {
            MenuBarLabel()
                .modelContainer(container)
        }

        Settings {
            SettingsView()
        }
    }
}
