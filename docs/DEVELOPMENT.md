# Developing Todo Focus

How to build, run and release Todo Focus from source. For what the app should do, see the [PRD](PRD.md); for what's next, the [backlog](backlog/README.md).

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

Then open `TodoFocus.xcodeproj` in Xcode and press ⌘R to run, or ⌘U to run the tests. If Xcode shows "Missing package product KeyboardShortcuts" after regenerating, use File → Packages → Resolve Package Versions, or close and reopen the project.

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
    ├── PRD.md               # Product requirements (kept in sync with the Figma spec)
    ├── DEVELOPMENT.md       # This file
    ├── backlog/             # Features to add
    ├── changelog/           # What changed, by version
    └── previews/            # Screenshots
```

## Previewing with sample data

Debug builds can start with the sample tasks from the design, kept in memory so your real tasks are untouched. In Xcode, add these to Product → Scheme → Edit Scheme → Run → Arguments, or pass them on the command line:

- `-sampleData YES` loads the sample lists and tasks
- `-sampleDataEmpty YES` (with the above) leaves My Tasks with no open tasks, to see the "All done" state
- `-layout compact` or `-layout standard`, and `-sidebarCollapsed YES` or `NO`
- `-previewEditFocus YES` opens the Focus Now task for editing; `-previewConfirmClear YES` opens the Clear prompt; `-previewAddTask YES` opens the Add task field
- `-snapshotPath <path>` saves a PNG of the window and quits. Because of the app sandbox, the path must be inside `~/Library/Containers/dev.todofocus.TodoFocus/Data/`. Launch with `open -g -n "<app>" --args …` so the app stays in the background and doesn't catch your typing.

## Making a release

1. Set the version: `MARKETING_VERSION` in `project.yml`, then run `xcodegen generate`.
2. Build the Release app. `ONLY_ACTIVE_ARCH=NO` makes it run on both Apple Silicon and Intel Macs:

   ```bash
   xcodebuild -project TodoFocus.xcodeproj -scheme TodoFocus -configuration Release -derivedDataPath build/release ONLY_ACTIVE_ARCH=NO clean build
   ```

3. Package it into a DMG with a shortcut to Applications (replace `0.1.0` with the version):

   ```bash
   mkdir -p build/dmg-staging && rm -rf "build/dmg-staging/Todo Focus.app" && cp -R "build/release/Build/Products/Release/Todo Focus.app" build/dmg-staging/ && ln -sfn /Applications build/dmg-staging/Applications
   ```

   ```bash
   hdiutil create -volname "Todo Focus" -srcfolder build/dmg-staging -ov -format UDZO build/TodoFocus-0.1.0.dmg
   ```

4. In the [changelog](changelog/README.md), rename Unreleased to the version and date, then commit and push.
5. Publish the release with the DMG attached:

   ```bash
   gh release create v0.1.0 build/TodoFocus-0.1.0.dmg --title "Todo Focus 0.1.0" --notes-file notes.md
   ```

The app is signed ad hoc, not notarized, so people have to allow it once in System Settings → Privacy & Security. Notarizing needs a paid Apple Developer account and a Developer ID certificate.
