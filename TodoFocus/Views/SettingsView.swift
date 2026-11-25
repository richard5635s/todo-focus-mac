import SwiftUI

/// Settings window (PRD: "Settings"). The shortcut recorder and the menu bar
/// list picker are still to be built; the layout switch works.
struct SettingsView: View {
    @AppStorage("layout") private var layout = LayoutMode.standard

    var body: some View {
        Form {
            Section("Keyboard shortcut") {
                LabeledContent("Show or hide Todo Focus", value: "⌃⌥T")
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
