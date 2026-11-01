import Foundation
import AppKit
import Combine

final class LauncherStore: ObservableObject {
    static let shared = LauncherStore()

    @Published var config: LauncherConfig {
        didSet {
            save()
            onConfigChanged?()
        }
    }

    @Published var launchAtLogin: Bool = false {
        didSet {
            if launchAtLogin != oldValue {
                updateLaunchAgent(enabled: launchAtLogin)
            }
        }
    }

    var onConfigChanged: (() -> Void)?

    private let fileURL: URL
    private let launchAgentURL: URL
    private let launchAgentLabel = "com.utkuunal.menulauncher"

    private init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let folder = appSupport.appendingPathComponent("MenuLauncher", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        self.fileURL = folder.appendingPathComponent("config.json")

        let home = FileManager.default.homeDirectoryForCurrentUser
        let launchAgentsDir = home.appendingPathComponent("Library/LaunchAgents", isDirectory: true)
        self.launchAgentURL = launchAgentsDir.appendingPathComponent("\(launchAgentLabel).plist")

        if let data = try? Data(contentsOf: fileURL),
           let decoded = try? JSONDecoder().decode(LauncherConfig.self, from: data) {
            self.config = decoded
        } else {
            self.config = Self.defaultConfig()
            save()
        }

        self.launchAtLogin = FileManager.default.fileExists(atPath: launchAgentURL.path)
    }

    private static func defaultConfig() -> LauncherConfig {
        var sampleApps: [AppItem] = []
        let candidates = [
            ("Safari", "/Applications/Safari.app"),
            ("Sistem Ayarları", "/System/Applications/System Settings.app"),
            ("Terminal", "/System/Applications/Utilities/Terminal.app"),
            ("Notlar", "/System/Applications/Notes.app")
        ]
        for (name, path) in candidates {
            if FileManager.default.fileExists(atPath: path) {
                sampleApps.append(AppItem(name: name, path: path))
            }
        }

        let defaultGroup = AppGroup(
            name: "Hızlı Erişim",
            iconKind: .sfSymbol,
            iconValue: "bolt.fill",
            apps: sampleApps
        )

        let devGroup = AppGroup(
            name: "Geliştirme & Araçlar",
            iconKind: .sfSymbol,
            iconValue: "hammer.fill",
            apps: []
        )

        return LauncherConfig(
            statusBar: StatusBarConfig(
                iconKind: .sfSymbol,
                sfSymbolName: "square.grid.2x2.fill",
                emoji: "🚀",
                customImagePath: "",
                customImageIsTemplate: true
            ),
            groups: [defaultGroup, devGroup]
        )
    }

    func save() {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        if let data = try? encoder.encode(config) {
            try? data.write(to: fileURL, options: .atomic)
        }
    }

    // MARK: - Group Management

    @discardableResult
    func addGroup(name: String = "Yeni Grup") -> UUID {
        let group = AppGroup(name: name, iconKind: .sfSymbol, iconValue: "folder.fill", apps: [])
        config.groups.append(group)
        return group.id
    }

    func removeGroup(id: UUID) {
        config.groups.removeAll { $0.id == id }
    }

    func moveGroup(at index: Int, direction: Int) {
        let newIndex = index + direction
        guard config.groups.indices.contains(index),
              config.groups.indices.contains(newIndex) else { return }
        config.groups.swapAt(index, newIndex)
    }

    // MARK: - App Management

    func addApp(toGroup groupID: UUID, url: URL) {
        guard let gIdx = config.groups.firstIndex(where: { $0.id == groupID }) else { return }
        let path = url.path
        // Avoid exact duplicate in same group
        if config.groups[gIdx].apps.contains(where: { $0.path == path }) { return }

        let displayName = FileManager.default.displayName(atPath: path)
            .replacingOccurrences(of: ".app", with: "", options: .caseInsensitive)
        let item = AppItem(name: displayName, path: path)
        config.groups[gIdx].apps.append(item)
    }

    func removeApp(fromGroup groupID: UUID, appID: UUID) {
        guard let gIdx = config.groups.firstIndex(where: { $0.id == groupID }) else { return }
        config.groups[gIdx].apps.removeAll { $0.id == appID }
    }

    func moveApp(inGroup groupID: UUID, at index: Int, direction: Int) {
        guard let gIdx = config.groups.firstIndex(where: { $0.id == groupID }) else { return }
        let newIndex = index + direction
        guard config.groups[gIdx].apps.indices.contains(index),
              config.groups[gIdx].apps.indices.contains(newIndex) else { return }
        config.groups[gIdx].apps.swapAt(index, newIndex)
    }

    // MARK: - Launch at Login (LaunchAgent)

    private func updateLaunchAgent(enabled: Bool) {
        let fm = FileManager.default
        if enabled {
            let launchAgentsDir = launchAgentURL.deletingLastPathComponent()
            try? fm.createDirectory(at: launchAgentsDir, withIntermediateDirectories: true)

            let executablePath = Bundle.main.executablePath ?? ProcessInfo.processInfo.arguments[0]
            let plist: [String: Any] = [
                "Label": launchAgentLabel,
                "ProgramArguments": [executablePath],
                "RunAtLoad": true,
                "KeepAlive": false
            ]
            if let data = try? PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0) {
                try? data.write(to: launchAgentURL, options: .atomic)
            }
        } else {
            try? fm.removeItem(at: launchAgentURL)
        }
    }
}
