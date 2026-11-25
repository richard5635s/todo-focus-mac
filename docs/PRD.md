# Todo Focus — Product Requirements Document

*Status: Draft · Last updated: 2026-11-25*

> Source of truth: [Figma spec "Mac to-do list app"](https://www.figma.com/design/mpXlWwiVPQLZsrhSt7dS9P/Make-App?node-id=1-2). This file is a synced copy.

## 1. Overview

A to-do list app that highlights the one single task that you need to focus on. The app highlights by showing your current task on the top menu bar and is easily accessible with a shortcut.

## 2. Problem

<!-- What pain does the user have today with existing to-do apps? -->

In a world full of noise and distractions, it is getting harder for people to focus on a task. People take paper memos

## 3. Target users

<!-- Who is this for? -->

All mac users.

## 4. Goals and non-goals

**Goals**

**Non-goals**

## 5. Core features (MVP)

| Feature | Description | Priority |
|---|---|---|
| To-do list core features | - Add task, remove task, edit task<br>- Checking tasks that are done. This moves the task from the list and puts it inside "completed", which user can see in the bottom<br>- Reorder task by drag-and-drop |   |
| Easy toggle of app | Toggle to show app using shortcut (allow user to edit the shortcut, but provide a default shortcut, a combination that most likely will not overlap with macOS and popular app's shortcuts) |   |
| Highlight task | - Highlight the task that is on top of the list: inside the app, also in MacOS top menu bar |   |
| Multiple to-do lists | - One more layer of to-do list grouping. Allow user create multiple to-do lists, rename, delete them.<br>- The first to-do list "My Tasks" is there by default, cannot be deleted nor edited<br>- Allow moving in between task list by drag-and-drop<br>- This means, user needs to select which to-do list to highlight. |   |
| Menu bar item | - Shows the highlighted task's title in the macOS menu bar, cut off at 28 characters with "…"<br>- Clicking it opens a dropdown with: the full task title, "Complete task" (checks it off; the next task in that list becomes highlighted), and "Quit Todo Focus" |   |
| Collapsible sidebar | - The sidebar of lists can be collapsed and expanded with the sidebar button in the title bar |   |
| Compact layout | - A denser layout for smaller windows: shorter rows, Focus Now task on one line |   |
| List indicators | - Each list shows its number of open tasks<br>- The highlighted list shows a target icon in the sidebar and an "In menu bar" badge next to its title<br>- "My Tasks" shows a lock icon (cannot be renamed or deleted) |   |
| Task "⋯" menu | - Shown when hovering a task: Edit (⌘E), Move to list ›, Delete task (⌘⌫)<br>- "Move to list" is the non-drag way to move a task to another list |   |
| Keyboard shortcuts | - ⌘N add task, ⌘E edit task, ⌘⌫ delete task<br>- ⌃⌥T show/hide the app from anywhere (default, can be changed) |   |
| Completed section | - Collapsible, shows the number of completed tasks |   |

## 6. User flows

<!-- Key journeys, e.g. add a task, focus on today's tasks, complete a task. -->

1. The first to-do list "My Tasks" is already made.
2. User makes the first task there by pressing on "Add task" right below the label. Enter task name, and press enter or click outside the area to confirm. Each time user adds new task, the newest task will be the highlighted one, because then next ones are deprioritized.
3. User edits by directly selecting the task.
4. User deletes the task by tapping on miscellaneous button that shows when user hovers on the specific task
5. User can drag and drop to move the order of the task in the list, or to move it to other task list.
6. User can add a new task list by tapping on button "Create new list"
7. User clicks the task shown in the macOS menu bar to open a dropdown, where they can complete the highlighted task or quit the app.
8. User presses ⌃⌥T from anywhere to show or hide the app.

## 7. Platform and technical notes

- Platform: macOS 14 (Sonoma) or later
- Tech: Swift / SwiftUI, with SwiftData for storage
- Data storage / sync: Done locally (no sync)
- Font: SF Pro (the macOS system font), instead of Figtree used in the Wonder design
- App menu: only "About Todo Focus" and "Quit Todo Focus". No File, Edit, View, Window or Help menus. Standard text-editing shortcuts (⌘C, ⌘V, ⌘X, ⌘Z, ⌘A) must still work in text fields without a visible Edit menu.
- Design reference: Wonder file "Welcome to Wonder", Todo Focus artboards (Desktop, Top Bar, Sidebar Collapsed, Compact, Compact Collapsed)

## 8. Success metrics

- Number of tasks made
- Number of tasks that are done (complete rate)
- Engagement (days used. Count 1 day use when user creates or completes a task)

## 9. Open questions

- Dock icon or menu bar only? The app menu (About / Quit) only shows while the app is in front.
- What does the menu bar show when the highlighted list has no open tasks? For example "All done", or just an icon.
- Should the menu bar dropdown also have "Open Todo Focus"? Right now the only way to open the window is ⌃⌥T.
- Deleting a list: are its tasks deleted or moved to "My Tasks"? Is there a confirmation dialog?
- Can completed tasks be un-checked? Can the Completed section be cleared?
- Compact layout: switches automatically by window size, or a manual toggle?
- Dark mode: follow the system setting?
- Success metrics need data from users, but storage is local only: opt-in anonymous analytics, or stats shown only to the user?
- Designs still missing: empty states, Settings (shortcut picker), create / rename / delete list, menu bar dropdown.
- Goals, Non-goals and the Priority column are still empty.
