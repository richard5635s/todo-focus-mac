import SwiftData
import SwiftUI

@main
struct TodoFocusApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    /// One store shared by the window, the menu bar item and Settings. Data stays on this Mac.
    private let container: ModelContainer

    init() {
        container = Self.makeContainer()
    }

    var body: some Scene {
        Window("Todo Focus", id: "main") {
            MainView()
        }
        .defaultSize(width: 520, height: 680)
        .windowToolbarStyle(.unifiedCompact)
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

    private static func makeContainer() -> ModelContainer {
        #if DEBUG
        if SampleData.isEnabled {
            // In-memory sample data for previews and screenshots; real tasks are untouched.
            do {
                let config = ModelConfiguration(isStoredInMemoryOnly: true)
                let container = try ModelContainer(for: TaskList.self, TaskItem.self, configurations: config)
                SampleData.load(into: container.mainContext,
                                emptyFocusList: UserDefaults.standard.bool(forKey: "sampleDataEmpty"))
                return container
            } catch {
                fatalError("Could not create the sample database: \(error)")
            }
        }
        #endif
        do {
            let container = try ModelContainer(for: TaskList.self, TaskItem.self)
            TaskStore.ensureDefaultList(in: container.mainContext)
            return container
        } catch {
            fatalError("Could not open the task database: \(error)")
        }
    }
}
