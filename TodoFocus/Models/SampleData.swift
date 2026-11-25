#if DEBUG
import Foundation
import SwiftData

/// Sample lists and tasks matching the Wonder design, for previews and screenshots.
/// Used only when the app is launched with `-sampleData YES`, and kept in memory,
/// so it never touches your real tasks.
@MainActor
enum SampleData {
    static var isEnabled: Bool {
        UserDefaults.standard.bool(forKey: "sampleData")
    }

    static func load(into context: ModelContext, emptyFocusList: Bool = false) {
        let myTasks = TaskList(name: TaskList.defaultName, sortIndex: 0, isDefault: true, isHighlighted: true)
        context.insert(myTasks)
        if !emptyFocusList {
            let open = [
                "Reply to Dana about the venue contract",
                "Book dentist appointment for Thursday",
                "Draft agenda for Monday 1:1",
                "Pick up dry cleaning before 6",
                "Send Q4 invoices to Hollis & Co",
                "Renew passport — form DS-82",
            ]
            for (index, title) in open.enumerated() {
                context.insert(TaskItem(title: title, sortIndex: index, list: myTasks))
            }
        }
        for (index, title) in ["Back up photo library", "Order birthday gift for Sam", "Pay electricity bill"].enumerated() {
            let task = TaskItem(title: title, sortIndex: 100 + index, list: myTasks)
            task.isCompleted = true
            task.completedAt = Date(timeIntervalSinceNow: Double(-3600 * (3 - index)))
            context.insert(task)
        }
        for (index, (name, count)) in [("Work", 4), ("Groceries", 7), ("Thesis", 3)].enumerated() {
            let list = TaskList(name: name, sortIndex: index + 1)
            context.insert(list)
            for item in 0..<count {
                context.insert(TaskItem(title: "\(name) task \(item + 1)", sortIndex: item, list: list))
            }
        }
        try? context.save()
    }
}
#endif
