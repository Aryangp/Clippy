import AppKit

@MainActor
final class PasteController {
    private var previousApp: NSRunningApplication?

    /// Call this right BEFORE showing the panel.
    func rememberFrontmostApp() {
        previousApp = NSWorkspace.shared.frontmostApplication
    }

    /// Call this when the user picks an item.
    func pick(_ item: ClipItem, watcher: ClipboardWatcher, panel: NSPanel?) {
        watcher.copy(item)          // 1. put it on the clipboard
        panel?.close()              // 2. hide the popup
        previousApp?.activate()     // 3. bring the old app back

        // 4. Give the app a moment to come to the front, then press ⌘V.
        Task {
            try? await Task.sleep(for: .milliseconds(100))
            watcher.paste()
        }
    }
}
