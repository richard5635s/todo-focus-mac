import SwiftUI

extension Color {
    /// A color from a 0xRRGGBB value.
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

/// Colors from the Wonder design tokens (PRD section 7.1).
enum Palette {
    static let surface = Color.white
    static let muted = Color(hex: 0xF1F1F1)
    static let textPrimary = Color.black
    static let textSecondary = Color(hex: 0x474747)
    static let textTertiary = Color(hex: 0x6A6A6A)
    static let border = Color.black.opacity(0.08)
    static let borderEmphasized = Color(hex: 0xD4D4D4)
    static let accent = Color(hex: 0x1B1B1B)
    static let accentMuted = Color(hex: 0xD4D4D4)
    static let hover = Color.black.opacity(0.05)
    static let shadow = Color.black.opacity(0.15)
    /// The focus color. Used only for the Focus Now card, target icons and the "In menu bar" badge.
    static let focus = Color(hex: 0x1F5FD6)
    static let focusMuted = Color(hex: 0xA9C3F2)
    static let focusSubtle = Color(hex: 0xE8EFFC)
    static let error = Color(hex: 0xC9303A)
}

/// Corner radii (PRD section 7.1).
enum Radius {
    static let inner: CGFloat = 6
    static let element: CGFloat = 10
    static let container: CGFloat = 12
}

/// The two window layouts, switched manually in Settings.
enum LayoutMode: String, CaseIterable, Identifiable {
    case standard, compact
    var id: String { rawValue }
    var title: String { self == .standard ? "Standard" : "Compact" }
}

/// Sizes for Standard and Compact (PRD section 7.3).
struct Metrics: Sendable {
    var body: CGFloat
    var listTitle: CGFloat
    var focusTitle: CGFloat
    var sectionLabel: CGFloat
    var taskRow: CGFloat
    var sidebarRow: CGFloat
    var sidebarWidth: CGFloat
    var isCompact: Bool

    static let standard = Metrics(body: 14, listTitle: 20, focusTitle: 16, sectionLabel: 11,
                                  taskRow: 36, sidebarRow: 32, sidebarWidth: 168, isCompact: false)
    static let compact = Metrics(body: 13, listTitle: 17, focusTitle: 15, sectionLabel: 10,
                                 taskRow: 30, sidebarRow: 28, sidebarWidth: 156, isCompact: true)

    static func forLayout(_ layout: LayoutMode) -> Metrics {
        layout == .compact ? .compact : .standard
    }
}

private struct MetricsKey: EnvironmentKey {
    static let defaultValue = Metrics.standard
}

extension EnvironmentValues {
    var metrics: Metrics {
        get { self[MetricsKey.self] }
        set { self[MetricsKey.self] = newValue }
    }
}

/// Small uppercase label, e.g. "LISTS" or "UP NEXT".
struct SectionLabel: View {
    @Environment(\.metrics) private var m
    let text: String

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: m.sectionLabel, weight: .semibold))
            .tracking(0.55)
            .foregroundStyle(Palette.textSecondary)
            .padding(.horizontal, 8)
    }
}

/// The round checkbox used for tasks.
struct CheckCircle: View {
    var checked: Bool
    var size: CGFloat = 18
    var onBlue = false
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                if checked {
                    Circle().fill(Palette.borderEmphasized)
                    Image(systemName: "checkmark")
                        .font(.system(size: size * 0.5, weight: .bold))
                        .foregroundStyle(Palette.textTertiary)
                } else {
                    Circle()
                        .fill(onBlue ? Color.clear : Palette.surface)
                        .overlay(Circle().strokeBorder(onBlue ? Color.white : Palette.borderEmphasized, lineWidth: 1.5))
                }
            }
            .frame(width: size, height: size)
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(checked ? "Mark as not done" : "Mark as done")
    }
}
