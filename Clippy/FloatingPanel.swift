import SwiftUI

/// Shared look of the popup, used by both the window clip and the SwiftUI glass shape.
enum PanelStyle {
    static let cornerRadius: CGFloat = 26
}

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
        let hostingView = NSHostingView(rootView: content())

        // Clip the window's content to the rounded shape. Without this the window
        // is still a rectangle, and macOS draws its shadow/edge as a square outline
        // around the rounded glass.
        hostingView.wantsLayer = true
        hostingView.layer?.cornerRadius = PanelStyle.cornerRadius
        hostingView.layer?.cornerCurve = .continuous
        hostingView.layer?.masksToBounds = true
        contentView = hostingView
    }

    // Panels can't receive keyboard input unless this is true.
    override var canBecomeKey: Bool { true }

    // Close automatically when the user clicks somewhere else.
    override func resignKey() {
        super.resignKey()
        close()
    }

    /// Shows the panel next to the mouse pointer, always fully on screen.
    func showAtMouse() {
        let mouse = NSEvent.mouseLocation
        setFrameOrigin(Self.origin(for: frame.size, near: mouse))
        makeKeyAndOrderFront(nil)

        // The shadow is computed from the window's visible pixels. Recompute it
        // once SwiftUI has drawn, so it follows the rounded corners.
        Task { @MainActor [weak self] in
            self?.invalidateShadow()
        }
    }

    /// Picks where to put a panel of `size` near `mouse` so it stays fully visible.
    ///
    /// Preferred spot is below-right of the pointer. If that would run off the
    /// bottom (or right) edge, it flips above (or left of) the pointer instead,
    /// then clamps to the screen as a last resort. Uses `visibleFrame`, which
    /// excludes the menu bar and Dock, and the screen the mouse is actually on,
    /// so it works with multiple displays too. (AppKit's y axis points up.)
    private static func origin(for size: NSSize, near mouse: NSPoint) -> NSPoint {
        let screen = NSScreen.screens.first { NSMouseInRect(mouse, $0.frame, false) }
            ?? NSScreen.main
        guard let bounds = screen?.visibleFrame else {
            return NSPoint(x: mouse.x, y: mouse.y - size.height)
        }
        return panelOrigin(size: size, mouse: mouse, bounds: bounds)
    }
}

/// Pure positioning math, separated from NSScreen so it's easy to check.
func panelOrigin(size: NSSize, mouse: NSPoint, bounds: NSRect) -> NSPoint {
    // Horizontal: right of the pointer, or left of it if there's no room.
    var x = mouse.x
    if x + size.width > bounds.maxX {
        x = mouse.x - size.width
    }

    // Vertical: below the pointer, or above it if there's no room.
    var y = mouse.y - size.height
    if y < bounds.minY {
        y = mouse.y
    }

    // Final clamp so no edge is ever off screen (e.g. pointer in the Dock area,
    // or a panel taller/wider than the space on either side).
    // If the screen is smaller than the panel, keep the top-left (search box) visible.
    x = max(min(x, bounds.maxX - size.width), bounds.minX)
    y = min(max(y, bounds.minY), bounds.maxY - size.height)
    return NSPoint(x: x, y: y)
}
