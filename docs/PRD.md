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
| Menu bar item | - Shows the highlighted task's title in the macOS menu bar, cut off at 28 characters with "…"<br>- Clicking it opens a dropdown with: the full task title, "Complete task" (checks it off; the next task in that list becomes highlighted), and "Quit Todo Focus"<br>- When the highlighted list has no open tasks, the menu bar shows "All done" |   |
| Collapsible sidebar | - The sidebar of lists can be collapsed and expanded with the sidebar button in the title bar |   |
| Compact layout | - A denser layout: shorter rows, Focus Now task on one line<br>- Switched on and off with a manual toggle (not automatic by window size) |   |
| List indicators | - Each list shows its number of open tasks<br>- The highlighted list shows a target icon in the sidebar and an "In menu bar" badge next to its title<br>- "My Tasks" shows a lock icon (cannot be renamed or deleted) |   |
| Task "⋯" menu | - Shown when hovering a task: Edit (⌘E), Move to list ›, Delete task (⌘⌫)<br>- "Move to list" is the non-drag way to move a task to another list<br>- The Focus Now task has the same actions: click its title to edit it, or right-click the card for Edit, Move to list and Delete task |   |
| Keyboard shortcuts | - ⌘N add task, ⌘E edit task, ⌘⌫ delete task<br>- ⌃⌥T show/hide the app from anywhere (default, can be changed) |   |
| Completed section | - Collapsible, shows the number of completed tasks<br>- Completed tasks can be unchecked, which moves them back to the list<br>- "Clear" asks for confirmation, then deletes all completed tasks in that list |   |
| Dock icon | - The app has a Dock icon. Clicking it opens the window (a second way to open it besides ⌃⌥T) |   |
| List actions | - Right-click a list in the sidebar for: Rename, Show in menu bar, Delete list<br>- Deleting a list shows a confirmation prompt first. Confirming deletes the list and all tasks in it (open and completed)<br>- "Create new list" adds an inline name field at the end of the sidebar; Return creates the list, Esc cancels |   |
| Settings | - Opened with the gear button in the title bar<br>- Keyboard shortcut: shortcut recorder for show/hide, with a reset to ⌃⌥T<br>- Layout: Standard / Compact switch (the manual toggle) |   |
| Empty state | - When a list has no open tasks, the task area shows "All done" with a short hint to add a task |   |

## 6. User flows

<!-- Key journeys, e.g. add a task, focus on today's tasks, complete a task. -->

1. The first to-do list "My Tasks" is already made.
2. User makes the first task there by pressing on "Add task" right below the label. Enter task name, and press enter or click outside the area to confirm. Each time user adds new task, the newest task will be the highlighted one, because then next ones are deprioritized.
3. User edits by directly selecting the task, including the Focus Now task. One click puts the cursor in the text, with no editing border.
4. User deletes the task by tapping on miscellaneous button that shows when user hovers on the specific task
5. User can drag and drop to move the order of the task in the list, or to move it to other task list.
6. User can add a new task list by tapping on button "Create new list"
7. User clicks the task shown in the macOS menu bar to open a dropdown, where they can complete the highlighted task or quit the app.
8. User presses ⌃⌥T from anywhere to show or hide the app.

## 7. Design

Visual spec for the screens in the Wonder file "Welcome to Wonder" (see Design reference in section 8). Behaviour is defined in sections 5 and 6; this section covers how it looks.

### 7.1 Design system

- Based on [Astryx](https://github.com/meta/astryx) (Meta's open-source design system), neutral theme.
- Font in the designs: Figtree (Astryx's font). The app uses SF Pro instead (section 8).
- Colors:
  - Surfaces: white; `#F1F1F1` for the muted surface (sidebar).
  - Text: black primary, `#474747` secondary, `#6A6A6A` tertiary (low-emphasis controls and completed tasks).
- Corner radii: 6px (small controls), 10px (rows, buttons, menus), 12px (window, cards).
- Icons: Lucide (Astryx's icon set).
- **Focus color: blue `#1F5FD6`.** Blue is the color most associated with calm, sustained concentration. It is used only where focus is meant: the Focus Now card, the target icons, and the "In menu bar" badge. Everything else stays neutral grey.

### 7.2 Window and layout

- The app window is 520px wide, about 35% of a 1440px-wide screen, so it stays out of the way.
- **Title bar:**
  - Left: window controls, the sidebar button, and the "Todo Focus" name.
  - Right: the ⌃⌥T shortcut hint and the settings button.
  - These controls use the lower-contrast tertiary grey.
- **Sidebar:** lists with counts, with "Create new list" pinned to the bottom. When the sidebar is collapsed, the window keeps its width and the task area fills it.
- **Task area:**
  - List title and "Add task".
  - The Focus Now card: the top task on a solid blue card.
  - "Up next" for the rest of the open tasks.
  - The Completed section at the bottom. Completed tasks show a filled grey check and struck-through text.
  - Scrolling: the list title, "Add task" and the Focus Now card stay fixed. Up next and Completed scroll together below them; Completed has no scroll area of its own.
  - The open "Add task" field and a task being edited have no border.

### 7.3 Standard and Compact sizing

| | Standard | Compact |
|---|---|---|
| Body text | 14px | 13px |
| List title | 20px | 17px |
| Focus Now task | 16px | 15px |
| Section labels (uppercase) | 11px | 10px |
| Task row height | 36px | 30px |
| Sidebar row height | 32px | 28px |
| Sidebar width | 168px | 156px |
| Title bar height | 38px | 36px |

## 8. Platform and technical notes

- Platform: macOS 14 (Sonoma) or later
- Tech: Swift / SwiftUI, with SwiftData for storage
- Data storage / sync: Done locally (no sync)
- Font: SF Pro (the macOS system font), instead of Figtree used in the Wonder design
- App menu: the standard macOS menus (File, Edit, View, Window, Help).
- Design reference: Wonder file "Welcome to Wonder", Todo Focus artboards (Desktop, Top Bar, Sidebar Collapsed, Compact, Compact Collapsed, plus Menu Bar Dropdown, Empty List, List Menu, New List, Settings and Delete List Confirmation added on 2026-11-25). The original five artboards show the full task title in the menu bar; the PRD's 28-character limit takes priority. The Settings artboard shows a menu bar list picker, which is not built (see the decisions log).

## 9. Success metrics

- Number of tasks made
- Number of tasks that are done (complete rate)
- Engagement (days used. Count 1 day use when user creates or completes a task)

## 10. Open questions

- Should the window narrow when the sidebar is collapsed, or keep its 520px width? (Current designs keep 520px.)
- App icon: the Dock icon needs an app icon, and the title bar currently shows only the "Todo Focus" name. A logo mark is still to be designed.
- Goals, Non-goals and the Priority column are intentionally left empty for now.

## 11. Decisions log

- 2026-11-25: Dock icon: yes. Clicking it opens the window.
- 2026-11-25: Empty highlighted list: menu bar shows "All done".
- 2026-11-25: Menu bar dropdown: full task title, Complete task, Quit. No "Open" item; the Dock icon and ⌃⌥T open the window.
- 2026-11-25: Delete list: shows a confirmation prompt, and deletes all tasks in the list. (Replaces the earlier "no confirmation" decision.)
- 2026-11-25: Completed tasks can be unchecked; "Clear" deletes all completed tasks.
- 2026-11-25: "Clear" shows a confirmation prompt first.
- 2026-11-25: The Focus Now task can be edited by clicking its title; right-clicking the card gives Edit, Move to list and Delete task.
- 2026-11-25: Compact layout: manual toggle.
- 2026-11-25: Missing designs (empty states, Settings, create / rename / delete list, menu bar dropdown) inferred from the existing Wonder designs and added as five new artboards.
- 2026-11-27: Editing a task (or typing a new one) needs one click or ⌘N, with no editing border.
- 2026-11-27: Only Up next and Completed scroll, together; the title, "Add task" and Focus Now card stay fixed.
- 2026-11-27: Keep the standard macOS app menus instead of only About and Quit.
- 2026-11-27: No menu bar list picker in Settings; the list is chosen by right-clicking it and picking "Show in menu bar".
- 2026-11-27: The menu bar title stays at up to 28 characters on every screen. On narrow screens (such as a MacBook with a notch) macOS may hide it when the menu bar is full.

## 12. Backlog

Features still to build, and post-MVP ideas, are tracked in [docs/backlog](https://github.com/richard5635s/todo-focus-mac/tree/main/docs/backlog). Changes made so far are in [docs/changelog](https://github.com/richard5635s/todo-focus-mac/tree/main/docs/changelog).
