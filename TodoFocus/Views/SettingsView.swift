import KeyboardShortcuts
import SwiftUI

/// Settings window (PRD: "Settings"). The menu bar list picker is still to be built.
struct SettingsView: View {
    @AppStorage("layout") private var layout = LayoutMode.standard

    var body: some View {
        Form {
            Section {
                LabeledContent {
                    HStack(spacing: 8) {
                        KeyboardShortcuts.Recorder(for: .toggleApp)
                        Button("Reset") { KeyboardShortcuts.reset(.toggleApp) }
                            .help("Reset to ⌃⌥T")
                    }
                } label: {
                    Text("Show or hide Todo Focus")
                    Text("Works from any app")
                }
            } header: {
                Text("Keyboard shortcut")
            } footer: {
                Text("Click the shortcut, then press a new key combination.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Section("Layout") {
                Picker("Window layout", selection: $layout) {
                    ForEach(LayoutMode.allCases) { mode in
                        Text(mode.title).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
            }
        }
        .formStyle(.grouped)
        .frame(width: 460)
        .preferredColorScheme(.light)
    }
}
