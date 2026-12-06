import Foundation
import Cocoa
import TGUIKit
import TelegramCore
import TelegramTheme
import InAppSettings

struct ChatListFolderShelfEntry {
    let folder: ChatListFilter
    let selected: Bool
    let unreadCount: Int
    let hasUnmutedUnread: Bool
}

final class ChatListFolderShelfRow: Control {
    private let titleView = TextView()
    private let countView = TextView()
    private let countBadge = View()
    private let entry: ChatListFolderShelfEntry

    init(entry: ChatListFolderShelfEntry, width: CGFloat, invoke: @escaping () -> Void) {
        self.entry = entry
        super.init(frame: NSMakeRect(0, 0, width, ChatListFolderShelves.rowHeight))
        titleView.userInteractionEnabled = false
        titleView.isSelectable = false
        countView.userInteractionEnabled = false
        countView.isSelectable = false
        addSubview(titleView)
        addSubview(countBadge)
        addSubview(countView)
        let title: String
        switch entry.folder {
        case .allChats:
            title = L.search.filterAllChats
        case let .filter(_, folderTitle, _, _):
            title = folderTitle.text
        }
        let titleLayout = TextViewLayout(.initialize(string: title, color: entry.selected ? theme.colors.accent : theme.colors.text, font: entry.selected ? .bold(10) : .medium(10)), maximumNumberOfLines: 1, truncationType: .end)
        titleLayout.measure(width: width - 6)
        titleView.update(titleLayout)
        if entry.unreadCount > 0 {
            let countLayout = TextViewLayout(.initialize(string: entry.unreadCount.prettyNumber, color: .white, font: .medium(8)), maximumNumberOfLines: 1)
            countLayout.measure(width: 24)
            countView.update(countLayout)
            countBadge.backgroundColor = entry.selected || entry.hasUnmutedUnread ? theme.colors.accent : theme.colors.grayIcon
            countBadge.layer?.cornerRadius = 6
        } else {
            countView.isHidden = true
            countBadge.isHidden = true
        }
        set(handler: { _ in
            invoke()
        }, for: .Click)
        setAccessibilityLabel(title)
        setAccessibilityRole(.button)
    }

    required init(frame frameRect: NSRect) {
        fatalError("init(frame:) has not been implemented")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layout() {
        super.layout()
        if !countView.isHidden {
            countBadge.frame = NSMakeRect(frame.width - countView.frame.width - 12, 0, countView.frame.width + 8, 12)
            countView.setFrameOrigin(NSMakePoint(countBadge.frame.minX + 4, countBadge.frame.minY + floorToScreenPixels((12 - countView.frame.height) / 2)))
        }
        titleView.setFrameOrigin(NSMakePoint(floorToScreenPixels((frame.width - titleView.frame.width) / 2), floorToScreenPixels((frame.height - titleView.frame.height) / 2) + 2))
    }
}

final class ChatListFolderShelves: NSView {
    static let rowHeight: CGFloat = 30

    private let backdrop: NSView
    private var rows: [ChatListFolderShelfRow] = []

    var contentHeight: CGFloat {
        return rows.isEmpty ? 0 : CGFloat(rows.count) * ChatListFolderShelves.rowHeight + 4
    }

    override init(frame frameRect: NSRect) {
        if #available(macOS 26.0, *) {
            let container = NSView(frame: frameRect)
            let blur = NSVisualEffectView(frame: frameRect)
            blur.material = .hudWindow
            blur.blendingMode = .withinWindow
            blur.state = .active
            blur.autoresizingMask = [.width, .height]
            container.addSubview(blur)
            let glass = NSGlassEffectView(frame: frameRect)
            glass.cornerRadius = 0
            glass.autoresizingMask = [.width, .height]
            container.addSubview(glass)
            backdrop = container
        } else {
            let effect = NSVisualEffectView(frame: frameRect)
            effect.material = .sidebar
            effect.blendingMode = .withinWindow
            effect.state = .active
            backdrop = effect
        }
        super.init(frame: frameRect)
        wantsLayer = true
        addSubview(backdrop)
        isHidden = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var isFlipped: Bool {
        return true
    }

    override func layout() {
        super.layout()
        backdrop.frame = bounds
        for (i, row) in rows.enumerated() {
            row.frame = NSMakeRect(0, 2 + CGFloat(i) * ChatListFolderShelves.rowHeight, bounds.width, ChatListFolderShelves.rowHeight)
        }
    }

    func set(entries: [ChatListFolderShelfEntry], width: CGFloat, invoke: @escaping (ChatListFilter) -> Void) {
        rows.forEach { $0.removeFromSuperview() }
        rows = entries.map { entry in
            ChatListFolderShelfRow(entry: entry, width: width, invoke: { invoke(entry.folder) })
        }
        rows.forEach { addSubview($0) }
        needsLayout = true
    }
}
