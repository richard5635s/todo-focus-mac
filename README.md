# Todo Focus

**A to-do app for Mac that keeps the one task you should be doing right now in your menu bar.**

[Download the latest version](https://github.com/richard5635s/todo-focus-mac/releases/latest) · free · macOS 14 or later

![Todo Focus: the Focus Now task on a blue card, with Up next and Completed below](docs/previews/preview-standard.png)

## What it is

Most to-do apps show you everything at once, and a long list makes it easy to lose track of what matters now. Todo Focus picks **one task** for you to focus on:

- **Focus Now.** The top task of your list sits on its own blue card. Everything else waits under *Up next*.
- **Always in sight.** That same task appears in the **macOS menu bar**, so you can see it over whatever app you're working in. Click it to mark it done, and the next task steps up.
- **Newest goes first.** A new task goes to the top and becomes your focus, on the idea that what just came up is usually what needs doing. Drag tasks to change the order.

It also has:

- Several lists (Work, Groceries…), and you choose which list shows in the menu bar
- Drag and drop to reorder tasks or move them to another list
- **⌃⌥T** from anywhere to show or hide the app (you can change it in Settings)
- A Completed section where you can uncheck tasks or clear them all
- Standard and Compact layouts

Your tasks stay on your Mac. There's no account and nothing is sent anywhere.

### Keep your focus task visible in the menu bar

On smaller screens, especially MacBooks with a notch, macOS hides menu bar items that don't fit, without any warning. If your focus task doesn't show:

1. **Move it to the right.** Hold **⌘** and drag the Todo Focus item next to the Control Center icon. macOS hides items from the left first, and it remembers where you put it.
2. **Make room.** Turn off menu bar items you don't need in **System Settings → Menu Bar**.

## Install

1. Download **TodoFocus-x.y.z.dmg** from the [latest release](https://github.com/richard5635s/todo-focus-mac/releases/latest) and open it.
2. Drag **Todo Focus** into **Applications**.
3. The first time you open it, macOS says it can't check the app for malicious software, because the app isn't notarized by Apple. Click **Done**, go to **System Settings → Privacy & Security**, scroll down, and click **Open Anyway** next to Todo Focus. You only need to do this once.

Todo Focus is new and still growing, so you may run into a rough edge or two. If you do, [let me know](#feedback): your feedback shapes what comes next.

## Requirements

- macOS 14 Sonoma or later
- A Mac with Apple Silicon or an Intel processor

## Feedback

Found a bug, or have an idea? [Open an issue](https://github.com/richard5635s/todo-focus-mac/issues/new) on GitHub.

For bugs, it helps to include:

- your macOS version and the Todo Focus version (Todo Focus → About Todo Focus)
- what you did, what you expected, and what happened instead
- a screenshot, if it shows the problem

You can see what's planned in the [backlog](docs/backlog/README.md) and what has changed in the [changelog](docs/changelog/README.md).

## Source code

Todo Focus is written in SwiftUI. To build it from source, see [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md).
