import AppKit
import KeyboardShortcuts

extension KeyboardShortcuts.Name {
    /// Shows or hides Todo Focus from any app. Default ⌃⌥T; can be changed in Settings.
    static let toggleApp = Self("toggleApp", default: .init(.t, modifiers: [.control, .option]))
}

/// Shows and hides the main window, for the global shortcut and the Dock icon.
@MainActor
final class WindowToggler {
    static let shared = WindowToggler()

    /// Opens the main window when it has been closed. Set by a view that is always alive
    /// (the menu bar label), because SwiftUI's openWindow is only available inside views.
    var openMainWindow: (() -> Void)?

    private init() {}

    /// Starts listening for the global shortcut.
    func registerShortcut() {
        KeyboardShortcuts.onKeyUp(for: .toggleApp) {
            MainActor.assumeIsolated { WindowToggler.shared.toggle() }
        }
    }

    /// If Todo Focus is in front with its window showing, hide it. Otherwise bring it to the front.
    func toggle() {
        if NSApp.isActive, let window = mainWindow, window.isVisible, !window.isMiniaturized {
            NSApp.hide(nil)
        } else {
            show()
        }
    }

    /// Brings the main window to the front, reopening it if it was closed.
    func show() {
        NSApp.unhide(nil)
        NSApp.activate()
        if let window = mainWindow {
            if window.isMiniaturized { window.deminiaturize(nil) }
            window.makeKeyAndOrderFront(nil)
        } else {
            openMainWindow?()
        }
    }

    /// The main Todo Focus window (not Settings or the menu bar dropdown).
    private var mainWindow: NSWindow? {
        NSApp.windows.first { $0.identifier?.rawValue.hasPrefix("main") == true }
    }
}

/// Handles app-level events SwiftUI doesn't cover.
final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        MainActor.assumeIsolated { WindowToggler.shared.registerShortcut() }
    }

    /// Clicking the Dock icon opens the window, even after it was closed (PRD: "Dock icon").
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        MainActor.assumeIsolated { WindowToggler.shared.show() }
        return false
    }
}
