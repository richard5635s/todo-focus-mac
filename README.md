# Todo Focus (macOS)

A focused to-do app for macOS.

> **Status:** Early skeleton. The app builds and runs with basic lists, tasks and a menu bar item. Requirements are in [`docs/PRD.md`](docs/PRD.md).

## Requirements

- macOS 14 (Sonoma) or later
- Xcode 26 or later
- [XcodeGen](https://github.com/yonaskolb/XcodeGen): `brew install xcodegen`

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

- "My Tasks" list created on first launch; data stored locally with SwiftData
- Add tasks (newest goes to the top and becomes Focus Now), check / uncheck, Clear completed
- Menu bar item showing the focus task (cut at 28 characters) or "All done", with Complete task and Quit
- Placeholder Settings window

Not built yet: the full Wonder design, create / rename / delete lists, drag and drop, the global ⌃⌥T shortcut, Compact layout, the About / Quit-only app menu, and the app icon.

## Saving your work to GitHub

After making changes:

```bash
git add -A
git commit -m "Describe what changed"
git push
```
