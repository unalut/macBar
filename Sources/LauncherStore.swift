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
        repairMovedItems()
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

    /// Writes a safety copy of the current config, then replaces it.
    func replaceConfig(_ newConfig: LauncherConfig) {
        saveNow()
        let df = DateFormatter()
        df.dateFormat = "yyyyMMdd-HHmmss"
        let timestamp = df.string(from: Date())
        let safetyURL = folderURL.appendingPathComponent("config.before-import-\(timestamp).json")
        do {
            if FileManager.default.fileExists(atPath: fileURL.path) {
                try FileManager.default.copyItem(at: fileURL, to: safetyURL)
            }
        } catch {
            NSLog("MenuLauncher: failed to create safety copy before import: \(error)")
        }
        config = newConfig
        migrateIfNeeded()
        saveNow()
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

    // MARK: - Missing & Moved Item Detection

    func itemExists(_ item: AppItem) -> Bool {
        switch item.kind {
        case .url:
            return true
        case .application, .folder:
            return FileManager.default.fileExists(atPath: item.path)
        }
    }

    @discardableResult
    func repairMovedItems() -> Int {
        var updated = config
        var changed = false

        for gIdx in updated.groups.indices {
            for aIdx in updated.groups[gIdx].apps.indices {
                let item = updated.groups[gIdx].apps[aIdx]
                if item.kind == .application && !FileManager.default.fileExists(atPath: item.path) {
                    if let bid = item.bundleIdentifier,
                       let newURL = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bid) {
                        updated.groups[gIdx].apps[aIdx].path = newURL.path
                        changed = true
                    }
                }
            }
        }

        if changed {
            self.config = updated
        }

        return missingItemCount()
    }

    func missingItemCount() -> Int {
        var count = 0
        for group in config.groups {
            for app in group.apps {
                if !itemExists(app) {
                    count += 1
                }
            }
        }
        return count
    }

    func relocateItem(groupID: UUID, itemID: UUID, to url: URL) {
        guard let gIdx = config.groups.firstIndex(where: { $0.id == groupID }),
              let iIdx = config.groups[gIdx].apps.firstIndex(where: { $0.id == itemID }) else { return }
        let path = url.path
        var isDir: ObjCBool = false
        let isFolder = FileManager.default.fileExists(atPath: path, isDirectory: &isDir) &&
                       isDir.boolValue &&
                       !NSWorkspace.shared.isFilePackage(atPath: path)
        config.groups[gIdx].apps[iIdx].path = path
        if isFolder {
            config.groups[gIdx].apps[iIdx].kind = .folder
            config.groups[gIdx].apps[iIdx].bundleIdentifier = nil
        } else {
            config.groups[gIdx].apps[iIdx].kind = .application
            config.groups[gIdx].apps[iIdx].bundleIdentifier = Bundle(url: url)?.bundleIdentifier
        }
    }

    func presentLocatePanel(groupID: UUID, itemID: UUID) {
        guard let group = group(id: groupID),
              let item = group.apps.first(where: { $0.id == itemID }) else { return }
        let panel = NSOpenPanel()
        panel.title = L(.locatePanelTitle, item.name)
        panel.allowsMultipleSelection = false
        if item.kind == .folder {
            panel.canChooseDirectories = true
            panel.canChooseFiles = false
        } else {
            panel.canChooseDirectories = false
            panel.canChooseFiles = true
            panel.allowedContentTypes = [.applicationBundle, .application]
            panel.directoryURL = URL(fileURLWithPath: "/Applications")
        }
        NSApp.activate(ignoringOtherApps: true)
        if panel.runModal() == .OK, let url = panel.url {
            relocateItem(groupID: groupID, itemID: itemID, to: url)
        }
    }
}

extension LauncherStore {
    static func icon(for item: AppItem, size: CGFloat) -> NSImage {
        if !LauncherStore.shared.itemExists(item) {
            let config = NSImage.SymbolConfiguration(paletteColors: [.systemOrange])
            let img = NSImage(systemSymbolName: "exclamationmark.triangle.fill", accessibilityDescription: nil)?
                .withSymbolConfiguration(config) ?? NSImage()
            let sized = NSImage(size: NSSize(width: size, height: size))
            sized.lockFocus()
            img.draw(in: NSRect(x: 0, y: 0, width: size, height: size))
            sized.unlockFocus()
            sized.isTemplate = false
            return sized
        }

        switch item.kind {
        case .url:
            if let url = URL(string: item.path),
               let appURL = NSWorkspace.shared.urlForApplication(toOpen: url) {
                let img = (NSWorkspace.shared.icon(forFile: appURL.path).copy() as? NSImage) ?? NSImage()
                img.size = NSSize(width: size, height: size)
                return img
            }
            let img = NSImage(systemSymbolName: "globe", accessibilityDescription: nil) ?? NSImage()
            let sized = NSImage(size: NSSize(width: size, height: size))
            sized.lockFocus()
            img.draw(in: NSRect(x: 0, y: 0, width: size, height: size))
            sized.unlockFocus()
            return sized

        case .application, .folder:
            let img = (NSWorkspace.shared.icon(forFile: item.path).copy() as? NSImage) ?? NSImage()
            img.size = NSSize(width: size, height: size)
            return img
        }
    }
}
