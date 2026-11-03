import Foundation
import ServiceManagement

final class LoginItemManager: ObservableObject {
    static let shared = LoginItemManager()
    @Published private(set) var isEnabled = false
    @Published private(set) var requiresApproval = false

    private let legacyPlistURL = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/LaunchAgents/com.utkuunal.menulauncher.plist")

    private init() { refresh() }

    func refresh() {
        let status = SMAppService.mainApp.status
        isEnabled = (status == .enabled)
        requiresApproval = (status == .requiresApproval)
    }

    /// Returns an error message, or nil on success.
    func setEnabled(_ enabled: Bool) -> String? {
        defer { refresh() }
        do {
            if enabled { try SMAppService.mainApp.register() }
            else { try SMAppService.mainApp.unregister() }
            return nil
        } catch {
            return error.localizedDescription
        }
    }

    /// v1 used a LaunchAgent plist. Remove it and keep the user's choice.
    func migrateLegacyLaunchAgent() {
        guard FileManager.default.fileExists(atPath: legacyPlistURL.path) else { return }
        try? FileManager.default.removeItem(at: legacyPlistURL)
        if SMAppService.mainApp.status != .enabled { _ = setEnabled(true) }
        refresh()
    }

    func openLoginItemsSettings() { SMAppService.openSystemSettingsLoginItems() }
}
