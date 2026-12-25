import SwiftUI

/// A borderless floating panel that hosts any SwiftUI view.
final class FloatingPanel<Content: View>: NSPanel {
    init(@ViewBuilder content: () -> Content) {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 320, height: 400),
            // .nonactivatingPanel = the app you were typing in stays active
            // .borderless = no title bar or window chrome; the SwiftUI view draws its own shape
            styleMask: [.nonactivatingPanel, .borderless, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        isFloatingPanel = true
        level = .floating                       // stay above normal windows
        isMovableByWindowBackground = true

        // Fully transparent window so the Liquid Glass shape in SwiftUI is all you see.
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        isReleasedWhenClosed = false            // we keep our own reference to it
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

        // Put a SwiftUI view inside an AppKit window.
        contentView = NSHostingView(rootView: content())
    }

    // Panels can't receive keyboard input unless this is true.
    override var canBecomeKey: Bool { true }

    // Close automatically when the user clicks somewhere else.
    override func resignKey() {
        super.resignKey()
        close()
    }

    /// Shows the panel with its top-left corner at the mouse pointer.
    func showAtMouse() {
        let mouse = NSEvent.mouseLocation
        setFrameTopLeftPoint(mouse)
        makeKeyAndOrderFront(nil)
    }
}
