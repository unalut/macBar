import Foundation
import AppKit

enum IconKind: String, Codable, CaseIterable {
    case sfSymbol = "sfSymbol"
    case emoji = "emoji"
    case customImage = "customImage"
    case none = "none"
}

enum ItemKind: String, Codable {
    case application, folder, url

    /// Used for v1 configs, which have no "kind" field.
    static func infer(fromPath path: String) -> ItemKind {
        if path.contains("://") { return .url }
        if path.lowercased().hasSuffix(".app") { return .application }
        var isDir: ObjCBool = false
        if FileManager.default.fileExists(atPath: path, isDirectory: &isDir), isDir.boolValue,
           !NSWorkspace.shared.isFilePackage(atPath: path) {
            return .folder
        }
        return .application
    }
}

struct AppItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    /// .application / .folder: absolute file path. .url: absolute URL string ("https://…").
    var path: String
    var kind: ItemKind = .application
    /// Only for .application. Used to find apps that were moved.
    var bundleIdentifier: String? = nil

    enum CodingKeys: String, CodingKey {
        case id, name, path, kind, bundleIdentifier
    }
}

extension AppItem {
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        self.name = try container.decodeIfPresent(String.self, forKey: .name) ?? ""
        let path = try container.decodeIfPresent(String.self, forKey: .path) ?? ""
        self.path = path
        self.kind = try container.decodeIfPresent(ItemKind.self, forKey: .kind) ?? ItemKind.infer(fromPath: path)
        self.bundleIdentifier = try container.decodeIfPresent(String.self, forKey: .bundleIdentifier)
    }
}

struct AppGroup: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var iconKind: IconKind = .sfSymbol
    var iconValue: String = "folder.fill"
    var apps: [AppItem] = []

    enum CodingKeys: String, CodingKey {
        case id, name, iconKind, iconValue, apps
    }
}

extension AppGroup {
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        self.name = try container.decodeIfPresent(String.self, forKey: .name) ?? ""
        self.iconKind = try container.decodeIfPresent(IconKind.self, forKey: .iconKind) ?? .sfSymbol
        self.iconValue = try container.decodeIfPresent(String.self, forKey: .iconValue) ?? "folder.fill"
        self.apps = try container.decodeIfPresent([AppItem].self, forKey: .apps) ?? []
    }
}

struct StatusBarConfig: Codable, Equatable {
    var iconKind: IconKind = .sfSymbol
    var sfSymbolName: String = "square.grid.2x2.fill"
    var emoji: String = "🚀"
    var customImagePath: String = ""
    var customImageIsTemplate: Bool = true

    static let bundlePrefix = "bundle:"
    /// Resolves "bundle:target_menubar_template.png" to a path inside Bundle.main.
    var resolvedCustomImagePath: String {
        guard customImagePath.hasPrefix(Self.bundlePrefix) else { return customImagePath }
        let file = String(customImagePath.dropFirst(Self.bundlePrefix.count))
        let name = (file as NSString).deletingPathExtension
        let ext = (file as NSString).pathExtension
        return Bundle.main.path(forResource: name, ofType: ext) ?? ""
    }

    enum CodingKeys: String, CodingKey {
        case iconKind, sfSymbolName, emoji, customImagePath, customImageIsTemplate
    }
}

extension StatusBarConfig {
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.iconKind = try container.decodeIfPresent(IconKind.self, forKey: .iconKind) ?? .sfSymbol
        self.sfSymbolName = try container.decodeIfPresent(String.self, forKey: .sfSymbolName) ?? "square.grid.2x2.fill"
        self.emoji = try container.decodeIfPresent(String.self, forKey: .emoji) ?? "🚀"
        self.customImagePath = try container.decodeIfPresent(String.self, forKey: .customImagePath) ?? ""
        self.customImageIsTemplate = try container.decodeIfPresent(Bool.self, forKey: .customImageIsTemplate) ?? true
    }
}

struct LauncherConfig: Codable, Equatable {
    var schemaVersion: Int = 2
    var statusBar: StatusBarConfig = StatusBarConfig()
    var groups: [AppGroup] = []

    enum CodingKeys: String, CodingKey {
        case schemaVersion, statusBar, groups
    }
}

extension LauncherConfig {
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.schemaVersion = try container.decodeIfPresent(Int.self, forKey: .schemaVersion) ?? 1
        self.statusBar = try container.decodeIfPresent(StatusBarConfig.self, forKey: .statusBar) ?? StatusBarConfig()
        self.groups = try container.decodeIfPresent([AppGroup].self, forKey: .groups) ?? []
    }
}

enum LinkValidator {
    /// Trims input, adds "https://" if no scheme, and returns nil if invalid.
    static func normalize(_ raw: String) -> URL? {
        var s = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !s.isEmpty, !s.contains(" ") else { return nil }
        if !s.contains("://") && !s.lowercased().hasPrefix("mailto:") { s = "https://" + s }
        guard let url = URL(string: s), let scheme = url.scheme?.lowercased(), !scheme.isEmpty else { return nil }
        if scheme == "http" || scheme == "https" {
            guard let host = url.host, host.contains(".") || host == "localhost" else { return nil }
        }
        return url
    }
    /// Default display name for a link: host without "www.", or the full string.
    static func defaultName(for url: URL) -> String {
        guard let host = url.host else { return url.absoluteString }
        return host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
    }
}
