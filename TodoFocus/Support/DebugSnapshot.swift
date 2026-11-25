#if DEBUG
import AppKit

/// Saves a PNG of the main window and quits, when launched with `-snapshotPath /path/to/file.png`.
/// Debug builds only; used to produce design previews without screen-recording permission.
@MainActor
enum DebugSnapshot {
    static var path: String? {
        UserDefaults.standard.string(forKey: "snapshotPath")
    }

    static func captureIfRequested() async {
        guard let path else { return }
        try? await Task.sleep(for: .seconds(1.5))
        guard let window = NSApp.windows.first(where: { $0.isVisible && $0.contentView != nil && !($0 is NSPanel) }),
              let frameView = window.contentView?.superview,
              let rep = frameView.bitmapImageRepForCachingDisplay(in: frameView.bounds) else {
            NSApp.terminate(nil)
            return
        }
        frameView.cacheDisplay(in: frameView.bounds, to: rep)
        if let data = rep.representation(using: .png, properties: [:]) {
            try? data.write(to: URL(fileURLWithPath: path))
        }
        NSApp.terminate(nil)
    }
}
#endif
