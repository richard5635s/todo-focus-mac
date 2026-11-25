import KeyboardShortcuts
import SwiftData
import SwiftUI

/// The main window: title bar, lists sidebar and the task panel.
struct MainView: View {
    @Query(sort: \TaskList.sortIndex) private var lists: [TaskList]
    @AppStorage("layout") private var layout = LayoutMode.standard
    @AppStorage("sidebarCollapsed") private var sidebarCollapsed = false
    @State private var selectedListID: PersistentIdentifier?
    /// The current show/hide shortcut, shown as a hint in the title bar.
    @State private var shortcutText = KeyboardShortcuts.getShortcut(for: .toggleApp)?.description

    private var selectedList: TaskList? {
        lists.first { $0.id == selectedListID } ?? lists.first(where: \.isDefault) ?? lists.first
    }

    var body: some View {
        HStack(spacing: 0) {
            if !sidebarCollapsed {
                SidebarView(lists: lists, selectedListID: $selectedListID)
                Rectangle().fill(Palette.border).frame(width: 1)
            }
            if let list = selectedList {
                TaskPanelView(list: list, lists: lists)
                    .id(list.id)
            } else {
                Spacer()
            }
        }
        .frame(minWidth: 440, minHeight: 480)
        .background(Palette.surface)
        .environment(\.metrics, Metrics.forLayout(layout))
        // Dark mode is in the backlog; the design is light only for now.
        .preferredColorScheme(.light)
        #if DEBUG
        .task { await DebugSnapshot.captureIfRequested() }
        #endif
        .onReceive(NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)) { _ in
            // Keep the hint in sync when the shortcut is changed in Settings.
            let text = KeyboardShortcuts.getShortcut(for: .toggleApp)?.description
            if text != shortcutText { shortcutText = text }
        }
        .navigationTitle("Todo Focus")
        .toolbar {
            ToolbarItem(placement: .navigation) {
                Button {
                    withAnimation(.easeOut(duration: 0.15)) { sidebarCollapsed.toggle() }
                } label: {
                    Image(systemName: "sidebar.left")
                }
                .help(sidebarCollapsed ? "Show sidebar" : "Hide sidebar")
            }
            ToolbarItemGroup(placement: .primaryAction) {
                if let shortcutText {
                    Text(shortcutText)
                        .font(.system(size: 11, weight: .medium))
                        .tracking(0.3)
                        .foregroundStyle(Palette.textTertiary)
                        .padding(.horizontal, 6)
                        .frame(height: 20)
                        .background(Palette.muted, in: RoundedRectangle(cornerRadius: Radius.inner))
                        .overlay(RoundedRectangle(cornerRadius: Radius.inner).strokeBorder(Palette.border))
                        .help("Show or hide Todo Focus from any app")
                }
                SettingsLink {
                    Image(systemName: "gearshape")
                }
                .help("Settings")
            }
        }
    }
}
