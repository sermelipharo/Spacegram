import Foundation
import Cocoa
import TelegramCore
import TelegramTheme
import InAppSettings

public final class ChatListFolderRowItem : ChatListRow {
    let folder: ChatListFilter
    let selected: Bool
    let unreadCount: Int
    let hasUnmutedUnread: Bool
    let invoke: () -> Void

    init(_ initialSize: NSSize, stableId: AnyHashable, folder: ChatListFilter, selected: Bool, unreadCount: Int, hasUnmutedUnread: Bool, invoke: @escaping () -> Void) {
        self.folder = folder
        self.selected = selected
        self.unreadCount = unreadCount
        self.hasUnmutedUnread = hasUnmutedUnread
        self.invoke = invoke
        super.init(initialSize, stableId: stableId)
    }

    public override var height: CGFloat {
        return 30
    }

    var title: String {
        switch folder {
        case .allChats:
            return L.search.filterAllChats
        case let .filter(_, folderTitle, _, _):
            return folderTitle.text
        }
    }
}
