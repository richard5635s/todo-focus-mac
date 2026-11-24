# Todo Focus — Product Requirements Document

*Status: Draft · Last updated: 2026-11-24*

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

## 6. User flows

<!-- Key journeys, e.g. add a task, focus on today's tasks, complete a task. -->

1. The first to-do list "My Tasks" is already made.
2. User makes the first task there by pressing on "Add task" right below the label. Enter task name, and press enter or click outside the area to confirm. Each time user adds new task, the newest task will be the highlighted one, because then next ones are deprioritized.
3. User edits by directly selecting the task.
4. User deletes the task by tapping on miscellaneous button that shows when user hovers on the specific task
5. User can drag and drop to move the order of the task in the list, or to move it to other task list.
6. User can add a new task list by tapping on button "Create new list"

## 7. Platform and technical notes

- Platform: macOS (minimum version TBD)
- Tech: Swift / SwiftUI (TBD)
- Data storage / sync: Done locally

## 8. Success metrics

- Number of tasks made
- Number of tasks that are done (complete rate)
- Engagement (days used. Count 1 day use when user creates or completes a task)

## 9. Open questions
