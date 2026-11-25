import SwiftUI

/// Settings window (PRD: "Settings"). Placeholder until the shortcut recorder,
/// layout switch and menu bar list picker are built.
struct SettingsView: View {
    @AppStorage("layout") private var layout = "standard"

    var body: some View {
        Form {
            Section("Keyboard shortcut") {
                LabeledContent("Show or hide Todo Focus", value: "⌃⌥T")
            }
            Section("Layout") {
                Picker("Window layout", selection: $layout) {
                    Text("Standard").tag("standard")
                    Text("Compact").tag("compact")
                }
                .pickerStyle(.segmented)
            }
        }
        .formStyle(.grouped)
        .frame(width: 460)
    }
}
