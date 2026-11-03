import Foundation
import AppKit
import Combine

final class LauncherStore: ObservableObject {
    static let shared = LauncherStore()

    @Published var config: LauncherConfig {
        didSet {
            scheduleSave()
            onConfigChanged?()
        }
    }

    var onConfigChanged: (() -> Void)?

    private let fileURL: URL
    private let folderURL: URL
    private var saveWorkItem: DispatchWorkItem?

    private init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let folder = appSupport.appendingPathComponent("MenuLauncher", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        self.folderURL = folder
        self.fileURL = folder.appendingPathComponent("config.json")

        if FileManager.default.fileExists(atPath: fileURL.path) {
            do {
                let data = try Data(contentsOf: fileURL)
                let decoded = try JSONDecoder().decode(LauncherConfig.self, from: data)
                self.config = decoded
            } catch {
                NSLog("MenuLauncher: corrupt config.json detected: \(error)")
                let df = DateFormatter()
                df.dateFormat = "yyyyMMdd-HHmmss"
                let timestamp = df.string(from: Date())
                let corruptURL = folder.appendingPathComponent("config.corrupt-\(timestamp).json")
                try? FileManager.default.moveItem(at: fileURL, to: corruptURL)
                self.config = Self.defaultConfig()
                self.saveNow()
            }
        } else {
            self.config = Self.defaultConfig()
            self.saveNow()
        }

        migrateIfNeeded()
    }

    private func migrateIfNeeded() {
        var updated = config
        var changed = false

        if updated.schemaVersion != 2 {
            updated.schemaVersion = 2
            changed = true
        }

        if updated.statusBar.customImagePath.contains(".app/Contents/Resources/") {
            let lastComponent = (updated.statusBar.customImagePath as NSString).lastPathComponent
            updated.statusBar.customImagePath = "bundle:" + lastComponent
            changed = true
        }

        for gIdx in updated.groups.indices {
            for aIdx in updated.groups[gIdx].apps.indices {
                let item = updated.groups[gIdx].apps[aIdx]
                if item.kind == .application && item.bundleIdentifier == nil {
                    if FileManager.default.fileExists(atPath: item.path) {
                        if let bid = Bundle(url: URL(fileURLWithPath: item.path))?.bundleIdentifier {
                            updated.groups[gIdx].apps[aIdx].bundleIdentifier = bid
                            changed = true
                        }
                    }
                }
            }
        }

        if changed {
            self.config = updated
            saveNow()
        }
    }

    private static func defaultConfig() -> LauncherConfig {
        var sampleApps: [AppItem] = []
        let candidates = [
            ("Safari", "/Applications/Safari.app"),
            ("System Settings", "/System/Applications/System Settings.app"),
            ("Terminal", "/System/Applications/Utilities/Terminal.app"),
            ("Notes", "/System/Applications/Notes.app")
        ]
        for (name, path) in candidates {
            if FileManager.default.fileExists(atPath: path) {
                var item = makeFileItem(url: URL(fileURLWithPath: path))
                item.name = name
                sampleApps.append(item)
            }
        }

        let defaultGroup = AppGroup(
            name: "Quick Access",
            iconKind: .sfSymbol,
            iconValue: "bolt.fill",
            apps: sampleApps
        )

        let devGroup = AppGroup(
            name: "Development & Tools",
            iconKind: .sfSymbol,
            iconValue: "hammer.fill",
            apps: []
        )

        return LauncherConfig(
            schemaVersion: 2,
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

    private func scheduleSave() {
        saveWorkItem?.cancel()
        let item = DispatchWorkItem { [weak self] in
            self?.saveNow()
        }
        saveWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3, execute: item)
    }

    func saveNow() {
        saveWorkItem?.cancel()
        saveWorkItem = nil
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        do {
            let data = try encoder.encode(config)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            NSLog("MenuLauncher: failed to save config: \(error)")
        }
    }

    // MARK: - Group Management

    func group(id: UUID) -> AppGroup? {
        config.groups.first { $0.id == id }
    }

    func updateGroup(id: UUID, _ mutate: (inout AppGroup) -> Void) {
        guard let idx = config.groups.firstIndex(where: { $0.id == id }) else { return }
        mutate(&config.groups[idx])
    }

    @discardableResult
    func addGroup(name: String) -> UUID {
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

    // MARK: - Item Management

    func updateItem(groupID: UUID, itemID: UUID, _ mutate: (inout AppItem) -> Void) {
        guard let gIdx = config.groups.firstIndex(where: { $0.id == groupID }),
              let iIdx = config.groups[gIdx].apps.firstIndex(where: { $0.id == itemID }) else { return }
        mutate(&config.groups[gIdx].apps[iIdx])
    }

    private static func makeFileItem(url: URL) -> AppItem {
        let path = url.path
        let displayName = FileManager.default.displayName(atPath: path)
            .replacingOccurrences(of: ".app", with: "", options: .caseInsensitive)
        var isDir: ObjCBool = false
        let isFolder = FileManager.default.fileExists(atPath: path, isDirectory: &isDir) &&
                       isDir.boolValue &&
                       !NSWorkspace.shared.isFilePackage(atPath: path)
        if isFolder {
            return AppItem(name: displayName, path: path, kind: .folder, bundleIdentifier: nil)
        } else {
            let bid = Bundle(url: url)?.bundleIdentifier
            return AppItem(name: displayName, path: path, kind: .application, bundleIdentifier: bid)
        }
    }

    func addFileItem(toGroup groupID: UUID, url: URL) {
        guard let gIdx = config.groups.firstIndex(where: { $0.id == groupID }) else { return }
        let path = url.path
        if config.groups[gIdx].apps.contains(where: { $0.path == path }) { return }
        let item = Self.makeFileItem(url: url)
        config.groups[gIdx].apps.append(item)
    }

    func addLinkItem(toGroup groupID: UUID, name: String, url: URL) {
        guard let gIdx = config.groups.firstIndex(where: { $0.id == groupID }) else { return }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalName = trimmed.isEmpty ? LinkValidator.defaultName(for: url) : trimmed
        let item = AppItem(name: finalName, path: url.absoluteString, kind: .url, bundleIdentifier: nil)
        config.groups[gIdx].apps.append(item)
    }

    func removeItem(fromGroup groupID: UUID, itemID: UUID) {
        guard let gIdx = config.groups.firstIndex(where: { $0.id == groupID }) else { return }
        config.groups[gIdx].apps.removeAll { $0.id == itemID }
    }

    func moveItem(inGroup groupID: UUID, at index: Int, direction: Int) {
        guard let gIdx = config.groups.firstIndex(where: { $0.id == groupID }) else { return }
        let newIndex = index + direction
        guard config.groups[gIdx].apps.indices.contains(index),
              config.groups[gIdx].apps.indices.contains(newIndex) else { return }
        config.groups[gIdx].apps.swapAt(index, newIndex)
    }
}
