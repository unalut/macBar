import AppKit
import UniformTypeIdentifiers

enum BackupManager {
    static func exportBackup(store: LauncherStore) {
        let panel = NSSavePanel()
        panel.title = L(.backupExportPanelTitle)
        panel.allowedContentTypes = [.json]
        panel.canCreateDirectories = true
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd"
        panel.nameFieldStringValue = "MenuLauncher-Backup-\(df.string(from: Date())).json"

        NSApp.activate(ignoringOtherApps: true)
        guard panel.runModal() == .OK, let url = panel.url else { return }

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        do {
            let data = try encoder.encode(store.config)
            try data.write(to: url, options: .atomic)
            Alerts.info(title: L(.backupExportSuccess))
        } catch {
            Alerts.info(title: L(.backupExportFailed, error.localizedDescription), style: .warning)
        }
    }

    static func importBackup(store: LauncherStore) {
        let panel = NSOpenPanel()
        panel.title = L(.backupImportPanelTitle)
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true

        NSApp.activate(ignoringOtherApps: true)
        guard panel.runModal() == .OK, let url = panel.url else { return }

        do {
            let data = try Data(contentsOf: url)
            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  json["groups"] is [Any] else {
                Alerts.info(title: L(.backupImportInvalid), style: .warning)
                return
            }

            let newConfig = try JSONDecoder().decode(LauncherConfig.self, from: data)

            let choice = Alerts.choose(
                title: L(.backupImportConfirmTitle),
                message: L(.backupImportConfirmMessage, url.lastPathComponent),
                buttons: [L(.backupImportReplace), L(.commonCancel)]
            )
            guard choice == 0 else { return }

            store.replaceConfig(newConfig)
            let missing = store.repairMovedItems()
            if missing == 0 {
                Alerts.info(title: L(.backupImportSuccess))
            } else {
                Alerts.info(title: L(.backupImportSuccess), message: L(.backupImportMissingItems, String(missing)))
            }
        } catch {
            Alerts.info(title: L(.backupImportInvalid), style: .warning)
        }
    }
}
