import AppKit
import SwiftUI

/// One AppKit popover for the sidebar. SwiftUI's popover is transient: on a
/// non-activating panel it often never appears while another app is active,
/// and leaves `isPresented` true so the next try does nothing.
struct PanelPopover<Content: View>: NSViewRepresentable {
    var id: String
    @Binding var isPresented: Bool
    var edge: NSRectEdge
    @ViewBuilder var content: () -> Content

    func makeCoordinator() -> Coordinator {
        Coordinator(id: id)
    }

    func sizeThatFits(_ proposal: ProposedViewSize, nsView: NSView, context: Context) -> CGSize? {
        CGSize(width: proposal.width ?? 38, height: proposal.height ?? 38)
    }

    func makeNSView(context: Context) -> NSView {
        let view = AnchorView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        context.coordinator.id = id
        context.coordinator.isPresented = $isPresented
        let anchor = nsView
        let presented = isPresented
        let itemID = id
        let itemEdge = edge
        let body = AnyView(content())
        func push() {
            PanelPopoverHost.shared.sync(
                id: itemID,
                presented: presented,
                anchor: anchor,
                edge: itemEdge,
                content: body
            ) {
                if isPresented { isPresented = false }
            }
        }
        (anchor as? AnchorView)?.onLayout = {
            guard presented, !PanelPopoverHost.shared.isShown else { return }
            push()
        }
        push()
    }

    final class Coordinator {
        var id: String
        var isPresented: Binding<Bool>
        init(id: String) {
            self.id = id
            self.isPresented = .constant(false)
        }
    }
}

private final class AnchorView: NSView {
    var onLayout: (() -> Void)?
    private var layingOut = false
    override func layout() {
        super.layout()
        guard !layingOut else { return }
        layingOut = true
        onLayout?()
        layingOut = false
    }
}

@MainActor
final class PanelPopoverHost: NSObject, NSPopoverDelegate {
    static let shared = PanelPopoverHost()

    private let popover = NSPopover()
    private let scrollView: NSScrollView = {
        let scroll = NSScrollView()
        scroll.drawsBackground = false
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
        scroll.hasHorizontalScroller = false
        scroll.borderType = .noBorder
        return scroll
    }()
    private let container = NSViewController()
    private var gate = PopoverGate()
    private var resizeToken = 0
    private var lastAnchor: NSView?
    var isShown: Bool { popover.isShown }
    private var host: NSHostingController<AnyView>?
    private var closers: [String: () -> Void] = [:]
    private var wantsOpen = Set<String>()
    /// True only while a close we started is in flight. An outside click
    /// leaves this false, so that dismiss clears the binding instead of
    /// looking like a cancelled switch.
    private var closeWasOurs = false
    private var pendingAnchor: NSView?
    private var pendingEdge: NSRectEdge = .minX
    private var pendingContent: AnyView?
    private var shownAnchor: NSView?
    private var shownEdge: NSRectEdge = .minX

    func sync(id: String, presented: Bool, anchor: NSView, edge: NSRectEdge, content: AnyView, onClose: @escaping () -> Void) {
        closers[id] = onClose
        lastAnchor = anchor
        if presented {
            wantsOpen.insert(id)
        } else {
            wantsOpen.remove(id)
        }
        if presented {
            guard ready(anchor) else { return }
            switch gate.present(id, isShown: popover.isShown) {
            case .update:
                host?.rootView = content
                resize(resetScroll: false)
                resizeSoon(resetScroll: false)
            case .show:
                show(content, from: anchor, edge: edge)
            case .closeThenShow:
                pendingAnchor = anchor
                pendingEdge = edge
                pendingContent = content
                requestClose()
            case .close, .ignore:
                break
            }
        } else if gate.dismiss(id, isShown: popover.isShown) == .close {
            requestClose()
        }
    }

    func popoverDidClose(_ notification: Notification) {
        let ours = closeWasOurs
        closeWasOurs = false
        let closed = gate.shownID
        let pending = gate.pendingID
        _ = gate.didClose()
        let nextAnchor = pendingAnchor
        let nextEdge = pendingEdge
        let nextContent = pendingContent
        let keptAnchor = shownAnchor
        let keptEdge = shownEdge
        let keptContent = host?.rootView
        pendingAnchor = nil
        pendingContent = nil
        if !ours {
            if let closed {
                let close = closers[closed]
                DispatchQueue.main.async { close?() }
            }
            return
        }
        let choice = PopoverGate.afterClose(closed: closed, pending: pending, stillWanted: wantsOpen)
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            switch choice {
            case .showNext(_, let drop):
                if let drop { self.closers[drop]?() }
                if let nextAnchor, let nextContent {
                    self.show(nextContent, from: nextAnchor, edge: nextEdge)
                }
            case .restore(let id):
                self.gate.noteRestored(id)
                if let keptAnchor, let keptContent {
                    self.show(keptContent, from: keptAnchor, edge: keptEdge)
                }
            case .notify(let id):
                self.closers[id]?()
            case .idle:
                break
            }
        }
    }

    private func requestClose() {
        closeWasOurs = true
        popover.performClose(nil)
    }

    private func ready(_ anchor: NSView) -> Bool {
        let target = anchor.bounds.width > 1 ? anchor : (anchor.superview ?? anchor)
        return target.window != nil && target.bounds.width > 1
    }

    private func show(_ content: AnyView, from anchor: NSView, edge: NSRectEdge) {
        let target = anchor.bounds.width > 1 ? anchor : (anchor.superview ?? anchor)
        guard target.window != nil else { return }
        let host = self.host ?? NSHostingController(rootView: content)
        host.sizingOptions = .intrinsicContentSize
        host.rootView = content
        self.host = host
        lastAnchor = target
        shownAnchor = target
        shownEdge = edge
        // Transient closes on a click outside the sheet. Semitransient would
        // close when the sidebar window itself is used, which is the anchor.
        popover.behavior = .transient
        popover.animates = true
        popover.delegate = self
        popover.appearance = NSAppearance(named: .darkAqua)
        resize(resetScroll: true)
        guard !popover.isShown else { return }
        let rect = target.bounds
        guard rect.width > 1 else { return }
        popover.show(relativeTo: rect, of: target, preferredEdge: edge)
        resizeSoon(resetScroll: true)
    }

    /// Ideal height, then capped to the visible screen. A longer list scrolls.
    private func resize(resetScroll: Bool) {
        guard let host else { return }
        let ideal = host.sizeThatFits(in: NSSize(width: 4000, height: 4000))
        guard ideal.width > 1, ideal.height > 1 else { return }
        let screen = (lastAnchor?.window?.screen ?? NSScreen.main)?.visibleFrame.height ?? 800
        let height = PopoverMeasure.height(ideal: ideal.height, screenVisible: screen)
        host.view.frame = NSRect(x: 0, y: 0, width: ideal.width, height: ideal.height)
        scrollView.documentView = host.view
        scrollView.hasVerticalScroller = ideal.height > height + 1
        if container.view !== scrollView {
            container.view = scrollView
        }
        if popover.contentViewController !== container {
            popover.contentViewController = container
        }
        let fitted = NSSize(width: ideal.width, height: height)
        container.preferredContentSize = fitted
        popover.contentSize = fitted
        if resetScroll, ideal.height > height {
            // NSHostingView is flipped, so y = 0 is the header. Later updates
            // must not jump a list the user has already scrolled.
            let topY: CGFloat = host.view.isFlipped ? 0 : max(0, ideal.height - height)
            scrollView.contentView.scroll(to: NSPoint(x: 0, y: topY))
        }
    }

    private func resizeSoon(resetScroll: Bool) {
        resizeToken += 1
        let token = resizeToken
        DispatchQueue.main.async { [weak self] in
            guard let self, self.resizeToken == token, self.popover.isShown else { return }
            self.resize(resetScroll: resetScroll)
        }
    }
}
