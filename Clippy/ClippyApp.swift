//
//  ClippyApp.swift
//  Clippy
//
//  Created by Aryan Gupta on 07/11/26.
//

import SwiftUI
import Carbon

@main
struct ClippyApp: App {
    // The app delegate owns the watcher, hotkey and popup panel.
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        MenuBarExtra("Clippy", systemImage: "doc.on.clipboard") {
            MenuContent(watcher: appDelegate.watcher, showPanel: appDelegate.showPanel)
        }
        Settings {
            SettingsView()
        }
    }
}

/// The items shown when you click the menu bar icon.
struct MenuContent: View {
    @ObservedObject var watcher: ClipboardWatcher
    let showPanel: () -> Void

    var body: some View {
        Button("Show Clipboard (⌥⌘V)", action: showPanel)
        Divider()
        ForEach(watcher.history.prefix(10)) { item in
            Button(String(item.title.prefix(50))) { watcher.copy(item) }
        }
        Divider()
        Button("Clear History") { watcher.clearHistory() }
        SettingsLink { Text("Settings…") }
        Button("Quit Clippy") { NSApp.terminate(nil) }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let watcher = ClipboardWatcher()
    private let pasteController = PasteController()
    private var hotKey: HotKey?
    private var panel: FloatingPanel<PickerView>?

    func applicationDidFinishLaunching(_ notification: Notification) {
        watcher.start()
        hotKey = HotKey(keyCode: kVK_ANSI_V, modifiers: cmdKey | optionKey) { [weak self] in
            self?.showPanel()
        }
    }

    func showPanel() {
        // Remember where the user was typing so we can paste back there.
        pasteController.rememberFrontmostApp()

        // Build a fresh panel each time so the search box and selection start clean.
        panel?.close()
        let newPanel = FloatingPanel {
            PickerView(
                watcher: watcher,
                onPick: { [weak self] item in
                    guard let self else { return }
                    self.pasteController.pick(item, watcher: self.watcher, panel: self.panel)
                },
                onCancel: { [weak self] in
                    self?.panel?.close()
                }
            )
        }
        panel = newPanel
        newPanel.showAtMouse()
    }
}
