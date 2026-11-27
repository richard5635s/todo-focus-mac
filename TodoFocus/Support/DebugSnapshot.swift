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
        // Which control has the cursor, so previews can check that editing starts with one click.
        let responder = window.firstResponder
        let typing = (responder as? NSTextView)?.isFieldEditor == true
        let caret = (responder as? NSTextView).map { "\($0.selectedRange().location)/\($0.string.count)" } ?? "-"
        try? "typing=\(typing) caret=\(caret)\n".write(
            toFile: (path as NSString).deletingPathExtension + "-focus.txt", atomically: true, encoding: .utf8)
        if let data = rep.representation(using: .png, properties: [:]) {
            try? data.write(to: URL(fileURLWithPath: path))
        }
        // A prompt (sheet) is its own window; save it next to the main snapshot as "<name>-sheet.png".
        if let sheetView = window.attachedSheet?.contentView?.superview,
           let sheetRep = sheetView.bitmapImageRepForCachingDisplay(in: sheetView.bounds) {
            sheetView.cacheDisplay(in: sheetView.bounds, to: sheetRep)
            if let data = sheetRep.representation(using: .png, properties: [:]) {
                let sheetPath = (path as NSString).deletingPathExtension + "-sheet.png"
                try? data.write(to: URL(fileURLWithPath: sheetPath))
            }
        }
        exit(0)  // Quit right away; a normal quit waits while a prompt is open.
    }
}
#endif
