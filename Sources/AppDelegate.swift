import AppKit
import SwiftUI

final class MenuItemRef: NSObject {
    let groupID: UUID
    let itemID: UUID
    init(groupID: UUID, itemID: UUID) {
        self.groupID = groupID
        self.itemID = itemID
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private var statusItem: NSStatusItem!
    private var settingsWindow: NSWindow?
    private var aboutWindow: NSWindow?
    private let store = LauncherStore.shared
    private var isMenuOpen = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        LoginItemManager.shared.migrateLegacyLaunchAgent()
        setupMainMenuForShortcuts()

        NotificationCenter.default.addObserver(forName: .openSettingsRequested, object: nil, queue: .main) { [weak self] _ in
            self?.openSettingsWindow()
        }

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.autosaveName = "MenuLauncherMainStatusItem"

        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu

        updateStatusBarButton()
        rebuildMenu(menu)

        store.onConfigChanged = { [weak self] in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.updateStatusBarButton()
                if !self.isMenuOpen, let m = self.statusItem.menu {
                    self.rebuildMenu(m)
                }
            }
        }
    }

    func menuWillOpen(_ menu: NSMenu) {
        isMenuOpen = true
        store.repairMovedItems()
        rebuildMenu(menu)
    }

    func menuDidClose(_ menu: NSMenu) {
        isMenuOpen = false
    }

    func applicationWillTerminate(_ notification: Notification) {
        LauncherStore.shared.saveNow()
    }

    // MARK: - Status Bar Button

    private func updateStatusBarButton() {
        guard let button = statusItem.button else { return }
        let sb = store.config.statusBar

        button.image = nil
        button.title = ""

        switch sb.iconKind {
        case .sfSymbol:
            let symName = sb.sfSymbolName.isEmpty ? "square.grid.2x2.fill" : sb.sfSymbolName
            if let img = NSImage(systemSymbolName: symName, accessibilityDescription: "MenuLauncher") {
                let config = NSImage.SymbolConfiguration(pointSize: 14, weight: .medium)
                let configured = img.withSymbolConfiguration(config) ?? img
                configured.isTemplate = true
                button.image = configured
            } else {
                button.title = "❖"
            }

        case .emoji:
            button.title = sb.emoji.isEmpty ? "🚀" : sb.emoji

        case .customImage:
            if !sb.resolvedCustomImagePath.isEmpty,
               let rawImg = NSImage(contentsOfFile: sb.resolvedCustomImagePath) {
                let resized = resizeImage(rawImg, to: NSSize(width: 18, height: 18))
                resized.isTemplate = sb.customImageIsTemplate
                button.image = resized
            } else if let fallback = NSImage(systemSymbolName: "square.grid.2x2.fill", accessibilityDescription: nil) {
                fallback.isTemplate = true
                button.image = fallback
            }

        case .none:
            button.title = "☰"
        }
    }

    // MARK: - Build Native NSMenu with Submenus

    private func rebuildMenu(_ menu: NSMenu) {
        menu.removeAllItems()

        if store.config.groups.isEmpty {
            let emptyItem = NSMenuItem(title: "Henüz grup yok", action: nil, keyEquivalent: "")
            emptyItem.isEnabled = false
            menu.addItem(emptyItem)
        } else {
            for group in store.config.groups {
                let groupTitle = group.name.isEmpty ? "İsimsiz Grup" : group.name
                let groupItem = NSMenuItem(title: groupTitle, action: nil, keyEquivalent: "")

                // Configure group icon
                switch group.iconKind {
                case .sfSymbol:
                    let sym = group.iconValue.isEmpty ? "folder.fill" : group.iconValue
                    if let img = NSImage(systemSymbolName: sym, accessibilityDescription: groupTitle) {
                        let config = NSImage.SymbolConfiguration(pointSize: 13, weight: .regular)
                        let configured = img.withSymbolConfiguration(config) ?? img
                        configured.isTemplate = true
                        groupItem.image = configured
                        groupItem.enforceImageVisibility()
                    }
                case .emoji:
                    let emo = group.iconValue.isEmpty ? "📁" : group.iconValue
                    groupItem.title = "\(emo)  \(groupTitle)"
                case .none, .customImage:
                    break
                }

                // Create submenu for apps/folders in this group
                let submenu = NSMenu(title: groupTitle)
                if group.apps.isEmpty {
                    let noAppItem = NSMenuItem(title: "Öğe yok (Ayarlar'dan uygulama veya klasör ekleyin)", action: nil, keyEquivalent: "")
                    noAppItem.isEnabled = false
                    submenu.addItem(noAppItem)
                } else {
                    for app in group.apps {
                        let title = store.itemExists(app) ? app.name : "\(app.name) \(L(.menuItemMissingSuffix))"
                        let appItem = NSMenuItem(
                            title: title,
                            action: #selector(launchItemAction(_:)),
                            keyEquivalent: ""
                        )
                        appItem.target = self
                        appItem.representedObject = MenuItemRef(groupID: group.id, itemID: app.id)

                        let icon = LauncherStore.icon(for: app, size: 18)
                        appItem.image = icon
                        appItem.enforceImageVisibility()

                        submenu.addItem(appItem)
                    }
                }

                groupItem.submenu = submenu
                menu.addItem(groupItem)
            }
        }

        menu.addItem(NSMenuItem.separator())

        let aboutItem = NSMenuItem(
            title: "MenuLauncher Hakkında",
            action: #selector(openAboutWindow),
            keyEquivalent: ""
        )
        aboutItem.target = self
        if let infoImg = NSImage(systemSymbolName: "info.circle", accessibilityDescription: nil) {
            infoImg.isTemplate = true
            aboutItem.image = infoImg
            aboutItem.enforceImageVisibility()
        }
        menu.addItem(aboutItem)

        let settingsItem = NSMenuItem(
            title: "Düzenle / Ayarlar...",
            action: #selector(openSettingsWindow),
            keyEquivalent: ","
        )
        settingsItem.target = self
        if let gearImg = NSImage(systemSymbolName: "slider.horizontal.3", accessibilityDescription: nil) {
            gearImg.isTemplate = true
            settingsItem.image = gearImg
            settingsItem.enforceImageVisibility()
        }
        menu.addItem(settingsItem)

        menu.addItem(NSMenuItem.separator())

        let quitItem = NSMenuItem(
            title: "Çıkış",
            action: #selector(quitApp),
            keyEquivalent: "q"
        )
        quitItem.target = self
        menu.addItem(quitItem)
    }

    // MARK: - Actions

    @objc private func launchItemAction(_ sender: NSMenuItem) {
        guard let ref = sender.representedObject as? MenuItemRef,
              let group = store.group(id: ref.groupID),
              let item = group.apps.first(where: { $0.id == ref.itemID }) else { return }

        if !store.itemExists(item) {
            handleMissingItem(groupID: ref.groupID, item: item)
            return
        }

        switch item.kind {
        case .url:
            guard let url = URL(string: item.path),
                  NSWorkspace.shared.open(url) else {
                Alerts.info(title: L(.openLinkFailed, item.path), style: .warning)
                return
            }

        case .folder:
            NSWorkspace.shared.selectFile(nil, inFileViewerRootedAtPath: item.path)

        case .application:
            let itemURL = URL(fileURLWithPath: item.path)
            let config = NSWorkspace.OpenConfiguration()
            config.activates = true
            NSWorkspace.shared.openApplication(at: itemURL, configuration: config) { _, error in
                if error != nil {
                    DispatchQueue.main.async {
                        NSWorkspace.shared.open(itemURL)
                    }
                }
            }
        }
    }

    private func handleMissingItem(groupID: UUID, item: AppItem) {
        let choice = Alerts.choose(
            title: L(.missingAlertTitle, item.name),
            message: L(.missingAlertMessage, item.path),
            buttons: [L(.commonLocate), L(.commonRemoveFromGroup), L(.commonCancel)]
        )
        switch choice {
        case 0:
            store.presentLocatePanel(groupID: groupID, itemID: item.id)
        case 1:
            store.removeItem(fromGroup: groupID, itemID: item.id)
        default:
            break
        }
    }

    @objc func openAboutWindow() {
        if aboutWindow == nil {
            let hostingController = NSHostingController(rootView: AboutView(isStandalone: true))
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 420, height: 490),
                styleMask: [.titled, .closable],
                backing: .buffered,
                defer: false
            )
            window.title = "MenuLauncher Hakkında"
            window.contentViewController = hostingController
            window.center()
            window.isReleasedWhenClosed = false
            aboutWindow = window
        }

        NSApp.activate(ignoringOtherApps: true)
        aboutWindow?.makeKeyAndOrderFront(nil)
        aboutWindow?.orderFrontRegardless()
    }

    @objc func openSettingsWindow() {
        if settingsWindow == nil {
            let hostingController = NSHostingController(rootView: SettingsView())
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 760, height: 520),
                styleMask: [.titled, .closable, .miniaturizable, .resizable],
                backing: .buffered,
                defer: false
            )
            window.title = "MenuLauncher — Gruplar ve Ayarlar"
            window.contentViewController = hostingController
            window.center()
            window.isReleasedWhenClosed = false
            settingsWindow = window
        }

        NSApp.activate(ignoringOtherApps: true)
        settingsWindow?.makeKeyAndOrderFront(nil)
        settingsWindow?.orderFrontRegardless()
    }

    @objc private func quitApp() {
        NSApplication.shared.terminate(nil)
    }

    // MARK: - Helpers

    private func resizeImage(_ image: NSImage, to targetSize: NSSize) -> NSImage {
        let newImage = NSImage(size: targetSize)
        newImage.lockFocus()
        image.draw(
            in: NSRect(origin: .zero, size: targetSize),
            from: NSRect(origin: .zero, size: image.size),
            operation: .copy,
            fraction: 1.0
        )
        newImage.unlockFocus()
        return newImage
    }

    private func setupMainMenuForShortcuts() {
        let mainMenu = NSMenu()

        let appMenuItem = NSMenuItem()
        mainMenu.addItem(appMenuItem)
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: "MenuLauncher Hakkında", action: #selector(openAboutWindow), keyEquivalent: "")
        appMenu.addItem(NSMenuItem.separator())
        appMenu.addItem(withTitle: "Ayarlar...", action: #selector(openSettingsWindow), keyEquivalent: ",")
        appMenu.addItem(NSMenuItem.separator())
        appMenu.addItem(withTitle: " Pencereyi Kapat", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        appMenu.addItem(withTitle: "Çıkış", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appMenuItem.submenu = appMenu

        let editMenuItem = NSMenuItem()
        mainMenu.addItem(editMenuItem)
        let editMenu = NSMenu(title: "Düzen")
        editMenu.addItem(withTitle: "Geri Al", action: Selector(("undo:")), keyEquivalent: "z")
        editMenu.addItem(withTitle: "Yinele", action: Selector(("redo:")), keyEquivalent: "Z")
        editMenu.addItem(NSMenuItem.separator())
        editMenu.addItem(withTitle: "Kes", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        editMenu.addItem(withTitle: "Kopyala", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        editMenu.addItem(withTitle: "Yapıştır", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        editMenu.addItem(withTitle: "Tümünü Seç", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        editMenuItem.submenu = editMenu

        NSApp.mainMenu = mainMenu
    }
}

// MARK: - Modern macOS Icon Compatibility

extension NSMenuItem {
    /// Ensures that the menu item icon is always visible across all macOS versions and architectures.
    ///
    /// In modern macOS versions (such as macOS 15+ / macOS 27+), AppKit introduced `preferredImageVisibility`
    /// (enum NSMenuItemImageVisibility: automatic = 0, visible = 1, hidden = 2) which defaults to `.automatic`
    /// and may hide icons in certain menu contexts. Setting this property to 1 (`.visible`) guarantees icon display.
    ///
    /// To ensure full compatibility across both older and newer SDKs (Intel macOS 14 Sonoma
    /// through modern Apple Silicon macOS 27+), this uses dynamic Objective-C selector dispatch
    /// so it compiles seamlessly on any SDK version and executes safely at runtime.
    func enforceImageVisibility() {
        let sel = NSSelectorFromString("setPreferredImageVisibility:")
        if responds(to: sel) {
            setValue(1, forKey: "preferredImageVisibility")
        }
    }
}
