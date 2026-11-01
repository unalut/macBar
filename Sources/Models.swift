import Foundation
import AppKit

enum IconKind: String, Codable, CaseIterable {
    case sfSymbol = "sfSymbol"
    case emoji = "emoji"
    case customImage = "customImage"
    case none = "none"
}

struct AppItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var path: String
}

struct AppGroup: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var iconKind: IconKind = .sfSymbol
    var iconValue: String = "folder.fill"
    var apps: [AppItem] = []
}

struct StatusBarConfig: Codable, Equatable {
    var iconKind: IconKind = .sfSymbol
    var sfSymbolName: String = "square.grid.2x2.fill"
    var emoji: String = "🚀"
    var customImagePath: String = ""
    var customImageIsTemplate: Bool = true
}

struct LauncherConfig: Codable, Equatable {
    var statusBar: StatusBarConfig = StatusBarConfig()
    var groups: [AppGroup] = []
}
