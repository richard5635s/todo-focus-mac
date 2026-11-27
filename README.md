# Todo Focus (macOS)

A focused to-do app for macOS.

> **Status:** Main window built to the Wonder design. Some features are still to come (see below). Requirements are in [`docs/PRD.md`](docs/PRD.md).

## Requirements

- macOS 14 (Sonoma) or later
- Xcode 26 or later
- [XcodeGen](https://github.com/yonaskolb/XcodeGen): `brew install xcodegen`
- Swift package (fetched by Xcode automatically): [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) for the global shortcut

## Open and run

The Xcode project is generated from `project.yml`. After adding, removing or renaming files, regenerate it:

```bash
xcodegen generate
```

Then open `TodoFocus.xcodeproj` in Xcode and press ⌘R to run, or ⌘U to run the tests.

From the terminal:

```bash
xcodebuild -project TodoFocus.xcodeproj -scheme TodoFocus -destination 'platform=macOS' test
```

## Repository layout

```
.
├── project.yml              # XcodeGen config (source of truth for the Xcode project)
├── TodoFocus.xcodeproj      # Generated from project.yml; don't edit by hand
├── TodoFocus/
│   ├── App/                 # App entry point and scenes (window, menu bar, Settings)
│   ├── Models/              # SwiftData models (TaskList, TaskItem) and TaskStore actions
│   ├── Views/               # SwiftUI views
│   ├── Support/             # Helpers, e.g. the 28-character menu bar title
│   └── Resources/           # Asset catalog, entitlements
├── TodoFocusTests/          # Unit tests (Swift Testing)
└── docs/
    └── PRD.md               # Product requirements document
```

## What works so far

![Main window, Standard layout](docs/previews/preview-standard.png)

- Main window built to the Wonder design: title bar, lists sidebar, Focus Now card, Up next, Completed
- "My Tasks" list created on first launch; data stored locally with SwiftData
- Add tasks (newest goes to the top and becomes Focus Now), check / uncheck, click any task (including Focus Now) to edit it
- Hover a task for the "⋯" menu: Edit, Move to list, Delete task
- Drag and drop: drag a task (or the Focus Now card) to reorder it, or onto a list in the sidebar to move it there
- Lists: create inline, right-click to Rename, Show in menu bar, or Delete (with confirmation; deletes its tasks)
- Completed section: collapse / expand, Clear (with confirmation)
- Global ⌃⌥T shortcut shows / hides the app from anywhere; change or reset it in Settings
- Clicking the Dock icon reopens the window after it was closed
- Collapsible sidebar; Standard / Compact layout switch in Settings
- Menu bar item showing the focus task (cut at 28 characters) or "All done", with Complete task and Quit

Not built yet: see the [backlog](docs/backlog/README.md). What changed so far: see the [changelog](docs/changelog/README.md).

### Previewing with sample data

Debug builds can start with the sample tasks from the design, kept in memory so your real tasks are untouched. In Xcode, add these to Product → Scheme → Edit Scheme → Run → Arguments, or pass them on the command line:

- `-sampleData YES` loads the sample lists and tasks
- `-sampleDataEmpty YES` (with the above) leaves My Tasks with no open tasks, to see the "All done" state
- `-layout compact` or `-layout standard`, and `-sidebarCollapsed YES` or `NO`
- `-previewEditFocus YES` opens the Focus Now task for editing; `-previewConfirmClear YES` opens the Clear prompt; `-previewAddTask YES` opens the Add task field

## Saving your work to GitHub

After making changes:

```bash
git add -A
git commit -m "Describe what changed"
git push
```
