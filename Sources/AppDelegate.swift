import AppKit
import SwiftUI
import Combine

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
    private var cancellables = Set<AnyCancellable>()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        LoginItemManager.shared.migrateLegacyLaunchAgent()
        rebuildMainMenu()

        Localizer.shared.$language
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self else { return }
                self.rebuildMainMenu()
                if let m = self.statusItem.menu { self.rebuildMenu(m) }
                self.settingsWindow?.title = L(.windowSettingsTitle)
                self.aboutWindow?.title = L(.menuAbout)
            }
            .store(in: &cancellables)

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
            let emptyItem = NSMenuItem(title: L(.menuNoGroups), action: nil, keyEquivalent: "")
            emptyItem.isEnabled = false
            menu.addItem(emptyItem)
        } else {
            for group in store.config.groups {
                let groupTitle = group.name.isEmpty ? L(.groupUnnamed) : group.name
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
                    let noAppItem = NSMenuItem(title: L(.menuGroupEmpty), action: nil, keyEquivalent: "")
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
            title: L(.menuAbout),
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
            title: L(.menuSettings),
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
            title: L(.menuQuit),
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
            let hostingController = NSHostingController(rootView: AboutView(isStandalone: true, onClose: { [weak self] in
                self?.aboutWindow?.close()
            }))
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 420, height: 600),
                styleMask: [.titled, .closable],
                backing: .buffered,
                defer: false
            )
            window.title = L(.menuAbout)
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
            // Let SwiftUI's minimum content size drive the window's minimum size,
            // so the content can never be clipped on the left/right (e.g. longer German labels).
            hostingController.sizingOptions = [.minSize]
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 1040, height: 660),
                styleMask: [.titled, .closable, .miniaturizable, .resizable],
                backing: .buffered,
                defer: false
            )
            window.title = L(.windowSettingsTitle)
            window.contentViewController = hostingController
            // Assigning contentViewController may shrink the window; restore a roomy default size.
            let fitting = hostingController.view.fittingSize
            window.setContentSize(NSSize(width: max(1040, fitting.width), height: max(660, fitting.height)))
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

    private func rebuildMainMenu() {
        let mainMenu = NSMenu()

        let appMenuItem = NSMenuItem()
        mainMenu.addItem(appMenuItem)
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: L(.menuAbout), action: #selector(openAboutWindow), keyEquivalent: "")
        appMenu.addItem(NSMenuItem.separator())
        appMenu.addItem(withTitle: L(.mainMenuSettings), action: #selector(openSettingsWindow), keyEquivalent: ",")
        appMenu.addItem(NSMenuItem.separator())
        appMenu.addItem(withTitle: L(.mainMenuCloseWindow), action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        appMenu.addItem(withTitle: L(.menuQuit), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appMenuItem.submenu = appMenu

        let editMenuItem = NSMenuItem()
        mainMenu.addItem(editMenuItem)
        let editMenu = NSMenu(title: L(.mainMenuEdit))
        editMenu.addItem(withTitle: L(.mainMenuUndo), action: Selector(("undo:")), keyEquivalent: "z")
        editMenu.addItem(withTitle: L(.mainMenuRedo), action: Selector(("redo:")), keyEquivalent: "Z")
        editMenu.addItem(NSMenuItem.separator())
        editMenu.addItem(withTitle: L(.mainMenuCut), action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        editMenu.addItem(withTitle: L(.mainMenuCopy), action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        editMenu.addItem(withTitle: L(.mainMenuPaste), action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        editMenu.addItem(withTitle: L(.mainMenuSelectAll), action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        editMenuItem.submenu = editMenu

        NSApp.mainMenu = mainMenu
    }
}

// MARK: - Modern macOS Icon Compatibility

extension NSMenuItem {
    /// Ensures that the menu item icon is always visible across all macOS versions and architectures.
    func enforceImageVisibility() {
        let sel = NSSelectorFromString("setPreferredImageVisibility:")
        if responds(to: sel) {
            setValue(1, forKey: "preferredImageVisibility")
        }
    }
}
