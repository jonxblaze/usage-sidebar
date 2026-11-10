import Foundation

/// Which popover AppKit is allowed to show. SwiftUI's popover on a
/// non-activating panel drops a present that does not cross closed, and a
/// second ring can close the one that just opened. This gate is the decision.
struct PopoverGate: Equatable {
    private(set) var shownID: String?
    private(set) var pendingID: String?

    enum Command: Equatable {
        /// Nothing is up. Show this id.
        case show
        /// This id is already up. Refresh its content, do not present again.
        case update
        /// Another id is up. Close it, then show this one from didClose.
        case closeThenShow
        /// This id is up and should close.
        case close
        case ignore
    }

    enum CloseEffect: Equatable {
        /// The popover finished closing and nothing is waiting.
        case notify(String)
        /// The popover finished closing. `closed` must drop its presented
        /// flag; `next` is what should show.
        case handoff(closed: String, next: String)
        /// Nothing was up, but a present is waiting.
        case show(String)
    }

    mutating func present(_ id: String, isShown: Bool) -> Command {
        if shownID == id {
            return isShown ? .update : .show
        }
        if isShown {
            pendingID = id
            return .closeThenShow
        }
        shownID = id
        pendingID = nil
        return .show
    }

    mutating func dismiss(_ id: String, isShown: Bool) -> Command {
        if pendingID == id { pendingID = nil }
        guard shownID == id else { return .ignore }
        if isShown { return .close }
        shownID = nil
        return .ignore
    }

    mutating func didClose() -> CloseEffect? {
        let closed = shownID
        shownID = nil
        if let next = pendingID {
            pendingID = nil
            shownID = next
            if let closed {
                return .handoff(closed: closed, next: next)
            }
            return .show(next)
        }
        if let closed { return .notify(closed) }
        return nil
    }

    /// `didClose` cleared the visible id. The sheet is coming back for `id`.
    mutating func noteRestored(_ id: String) {
        shownID = id
        pendingID = nil
    }
}

enum PopoverCloseChoice: Equatable {
    /// Show `next` and, when `drop` is set, clear that id's presented flag.
    case showNext(String, drop: String?)
    /// The close finished, but this id is still presented. Show it again.
    case restore(String)
    /// Nothing still wants this id. Clear its presented flag.
    case notify(String)
    case idle
}

extension PopoverGate {
    /// Decide from who was up, who was waiting, and who SwiftUI still has
    /// presented. A switch that was cancelled before the close finished
    /// restores the original id instead of turning it off.
    static func afterClose(closed: String?, pending: String?, stillWanted: Set<String>) -> PopoverCloseChoice {
        if let pending, stillWanted.contains(pending) {
            let drop = (closed != nil && closed != pending) ? closed : nil
            return .showNext(pending, drop: drop)
        }
        if let closed, stillWanted.contains(closed) {
            return .restore(closed)
        }
        if let closed {
            return .notify(closed)
        }
        return .idle
    }
}

enum PopoverMeasure {
    /// Sheet height is the content's ideal height, and never taller than the
    /// visible screen minus a margin. Past that, the sheet scrolls.
    static func height(ideal: CGFloat, screenVisible: CGFloat, margin: CGFloat = 64, floor: CGFloat = 160) -> CGFloat {
        let cap = max(floor, screenVisible - margin)
        return min(max(ideal, 1), cap)
    }
}
