import AppKit
import SwiftUI

extension View {
    /// Tracks cursor hover on a non-activating panel even while another app is active.
    func onPanelHover(_ perform: @escaping (Bool) -> Void) -> some View {
        background(PanelHoverTracker(onHover: perform))
    }
}

private struct PanelHoverTracker: NSViewRepresentable {
    var onHover: (Bool) -> Void

    func sizeThatFits(_ proposal: ProposedViewSize, nsView: PanelHoverNSView, context: Context) -> CGSize? {
        let width = proposal.width.flatMap { $0.isFinite ? $0 : nil } ?? 0
        let height = proposal.height.flatMap { $0.isFinite ? $0 : nil } ?? 0
        return CGSize(width: width, height: height)
    }

    func makeNSView(context: Context) -> PanelHoverNSView {
        let view = PanelHoverNSView()
        view.onHover = onHover
        return view
    }

    func updateNSView(_ nsView: PanelHoverNSView, context: Context) {
        nsView.onHover = onHover
    }
}

private final class PanelHoverNSView: NSView {
    var onHover: ((Bool) -> Void)?
    private var trackingArea: NSTrackingArea?
    private var isHovered = false
    private var hoverGeneration: UInt64 = 0

    override func hitTest(_ point: NSPoint) -> NSView? {
        nil
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let trackingArea {
            removeTrackingArea(trackingArea)
        }
        let inside = isCursorInside()
        var options: NSTrackingArea.Options = [.mouseEnteredAndExited, .activeAlways, .inVisibleRect]
        if inside {
            options.insert(.assumeInside)
        }
        let area = NSTrackingArea(rect: .zero, options: options, owner: self, userInfo: nil)
        addTrackingArea(area)
        trackingArea = area
        if inside != isHovered {
            isHovered = inside
            hoverGeneration &+= 1
            let gen = hoverGeneration
            DispatchQueue.main.async { [weak self] in
                guard let self, self.hoverGeneration == gen else { return }
                self.onHover?(inside)
            }
        }
    }

    override func mouseEntered(with event: NSEvent) {
        setHovered(true)
    }

    override func mouseExited(with event: NSEvent) {
        setHovered(false)
    }

    override func viewWillMove(toWindow newWindow: NSWindow?) {
        super.viewWillMove(toWindow: newWindow)
        if newWindow == nil, isHovered {
            isHovered = false
            hoverGeneration &+= 1
            let gen = hoverGeneration
            DispatchQueue.main.async { [weak self] in
                guard let self, self.hoverGeneration == gen else { return }
                self.onHover?(false)
            }
        }
    }

    private func setHovered(_ hovering: Bool) {
        guard hovering != isHovered else { return }
        isHovered = hovering
        hoverGeneration &+= 1
        onHover?(hovering)
    }

    private func isCursorInside() -> Bool {
        guard let window, window.isVisible, !bounds.isEmpty else { return false }
        let point = convert(window.mouseLocationOutsideOfEventStream, from: nil)
        return bounds.contains(point)
    }
}
