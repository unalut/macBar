import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct SettingsView: View {
    @ObservedObject private var loc = Localizer.shared
    @ObservedObject var store = LauncherStore.shared
    @ObservedObject private var login = LoginItemManager.shared

    @State private var selectedGroupID: UUID?
    @State private var linkSheet: LinkSheetContext?

    private let popularSymbols = [
        "folder.fill", "bolt.fill", "star.fill", "hammer.fill",
        "terminal.fill", "chevron.left.forwardslash.chevron.right", "globe", "paintbrush.fill",
        "music.note", "play.tv.fill", "gamecontroller.fill", "briefcase.fill",
        "bubble.left.and.bubble.right.fill", "cpu.fill", "externaldrive.fill", "sparkles",
        "square.grid.2x2.fill", "rocket.fill", "command", "macwindow"
    ]

    private let popularEmojis = [
        "🚀", "⚡️", "💻", "🛠", "🎨", "📁", "🌐", "💬", "🎵", "🎮", "📊", "⭐️"
    ]

    var body: some View {
        TabView {
            groupsAndAppsTab
                .tabItem {
                    Label(L(.tabGroups), systemImage: "folder.badge.gearshape")
                }

            generalSettingsTab
                .tabItem {
                    Label(L(.tabGeneral), systemImage: "menubar.rectangle")
                }

            AboutView(isStandalone: false)
                .tabItem {
                    Label(L(.tabAbout), systemImage: "info.circle")
                }
        }
        .frame(minWidth: 960, minHeight: 600)
        .sheet(item: $linkSheet) { ctx in
            LinkItemSheet(
                context: ctx,
                onSave: { context, url in
                    if let itemID = context.itemID {
                        store.updateItem(groupID: context.groupID, itemID: itemID) { item in
                            let trimmed = context.name.trimmingCharacters(in: .whitespacesAndNewlines)
                            item.name = trimmed.isEmpty ? LinkValidator.defaultName(for: url) : trimmed
                            item.path = url.absoluteString
                        }
                    } else {
                        store.addLinkItem(toGroup: context.groupID, name: context.name, url: url)
                    }
                    linkSheet = nil
                },
                onCancel: {
                    linkSheet = nil
                }
            )
        }
        .onAppear {
            store.repairMovedItems()
            login.refresh()
            if selectedGroupID == nil {
                selectedGroupID = store.config.groups.first?.id
            }
        }
    }

    // MARK: - Tab 1: Groups and Apps

    private var groupsAndAppsTab: some View {
        HSplitView {
            // Left column: Groups list
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text(L(.groupsHeader))
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                    Spacer()
                    Button(action: {
                        let newID = store.addGroup(name: L(.groupsNew))
                        selectedGroupID = newID
                    }) {
                        Label(L(.groupsNew), systemImage: "plus")
                            .font(.caption)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                }
                .padding(12)

                Divider()

                List(selection: $selectedGroupID) {
                    ForEach(Array(store.config.groups.enumerated()), id: \.element.id) { index, group in
                        HStack(spacing: 8) {
                            groupIconPreview(group: group)
                                .frame(width: 20, height: 20)

                            Text(group.name.isEmpty ? L(.groupUnnamed) : group.name)
                                .fontWeight(.medium)
                                .lineLimit(1)

                            Spacer()

                            Text(String(group.apps.count))
                                .font(.caption2)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.secondary.opacity(0.18))
                                .clipShape(Capsule())
                        }
                        .padding(.vertical, 3)
                        .tag(group.id)
                    }
                }
                .listStyle(.sidebar)

                Divider()

                // Reorder & Delete Group bar
                HStack(spacing: 8) {
                    if let selID = selectedGroupID,
                       let idx = store.config.groups.firstIndex(where: { $0.id == selID }) {
                        Button(action: { store.moveGroup(at: idx, direction: -1) }) {
                            Image(systemName: "arrow.up")
                        }
                        .disabled(idx == 0)
                        .help(L(.groupsMoveUp))

                        Button(action: { store.moveGroup(at: idx, direction: 1) }) {
                            Image(systemName: "arrow.down")
                        }
                        .disabled(idx >= store.config.groups.count - 1)
                        .help(L(.groupsMoveDown))

                        Spacer()

                        Button(role: .destructive, action: {
                            store.removeGroup(id: selID)
                            selectedGroupID = store.config.groups.first?.id
                        }) {
                            Image(systemName: "trash")
                                .foregroundColor(.red)
                        }
                        .help(L(.groupsDelete))
                    } else {
                        Spacer()
                    }
                }
                .padding(10)
            }
            .frame(minWidth: 230, idealWidth: 250, maxWidth: 300)

            // Right column: Selected group editor
            if let selID = selectedGroupID,
               store.group(id: selID) != nil {
                groupDetailEditor(groupID: selID)
                    .frame(minWidth: 640, maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "folder.badge.plus")
                        .font(.system(size: 40))
                        .foregroundColor(.secondary)
                    Text(L(.groupsEmptySelection))
                        .foregroundColor(.secondary)
                    Button(L(.groupsCreate)) {
                        selectedGroupID = store.addGroup(name: L(.groupsNew))
                    }
                }
                .frame(minWidth: 640, maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }

    @ViewBuilder
    private func groupDetailEditor(groupID: UUID) -> some View {
        let groupBinding = Binding<AppGroup>(
            get: { store.group(id: groupID) ?? AppGroup(name: "") },
            set: { newValue in store.updateGroup(id: groupID) { $0 = newValue } }
        )

        VStack(alignment: .leading, spacing: 16) {
            // Group Header Card
            GroupBox(label: Label(L(.groupSettings), systemImage: "slider.horizontal.3")) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        Text(L(.groupNameLabel))
                            .frame(width: 120, alignment: .trailing)
                        TextField(L(.groupNamePlaceholder), text: groupBinding.name)
                            .textFieldStyle(.roundedBorder)
                    }

                    HStack(spacing: 12) {
                        Text(L(.groupIconLabel))
                            .frame(width: 120, alignment: .trailing)
                        Picker("", selection: groupBinding.iconKind) {
                            Text(L(.iconKindSystem)).tag(IconKind.sfSymbol)
                            Text(L(.iconKindEmoji)).tag(IconKind.emoji)
                            Text(L(.iconKindNone)).tag(IconKind.none)
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 280)
                    }

                    if groupBinding.wrappedValue.iconKind == .sfSymbol {
                        HStack(alignment: .top, spacing: 12) {
                            Text(L(.groupPickIcon))
                                .frame(width: 120, alignment: .trailing)
                            VStack(alignment: .leading, spacing: 8) {
                                LazyVGrid(columns: Array(repeating: GridItem(.fixed(32), spacing: 6), count: 10), spacing: 6) {
                                    ForEach(popularSymbols, id: \.self) { sym in
                                        Button(action: {
                                            groupBinding.iconValue.wrappedValue = sym
                                        }) {
                                            Image(systemName: sym)
                                                .frame(width: 26, height: 26)
                                                .background(
                                                    groupBinding.iconValue.wrappedValue == sym
                                                        ? Color.accentColor.opacity(0.25)
                                                        : Color.clear
                                                )
                                                .cornerRadius(6)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                HStack {
                                    Text(L(.groupSFSymbolName))
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    TextField("folder.fill", text: groupBinding.iconValue)
                                        .textFieldStyle(.roundedBorder)
                                        .frame(width: 180)
                                }
                            }
                        }
                    } else if groupBinding.wrappedValue.iconKind == .emoji {
                        HStack(spacing: 12) {
                            Text(L(.groupPickEmoji))
                                .frame(width: 120, alignment: .trailing)
                            HStack(spacing: 6) {
                                ForEach(popularEmojis, id: \.self) { emo in
                                    Button(action: {
                                        groupBinding.iconValue.wrappedValue = emo
                                    }) {
                                        Text(emo)
                                            .font(.title3)
                                            .padding(4)
                                            .background(
                                                groupBinding.iconValue.wrappedValue == emo
                                                    ? Color.accentColor.opacity(0.25)
                                                    : Color.clear
                                            )
                                            .cornerRadius(6)
                                    }
                                    .buttonStyle(.plain)
                                }
                                TextField("🚀", text: groupBinding.iconValue)
                                    .textFieldStyle(.roundedBorder)
                                    .frame(width: 55)
                            }
                        }
                    }
                }
                .padding(8)
            }

            // Applications & Folders Section
            HStack(spacing: 8) {
                Text(L(.itemsHeader, String(groupBinding.wrappedValue.apps.count)))
                    .font(.headline)
                Spacer()

                Button(action: {
                    linkSheet = LinkSheetContext(groupID: groupID, itemID: nil, name: "", urlString: "")
                }) {
                    Label(L(.itemsAddLink), systemImage: "link.badge.plus")
                }
                .buttonStyle(.bordered)

                Button(action: {
                    pickFolders(forGroup: groupBinding.wrappedValue.id)
                }) {
                    Label(L(.itemsAddFolder), systemImage: "folder.badge.plus")
                }
                .buttonStyle(.bordered)

                Button(action: {
                    pickApplications(forGroup: groupBinding.wrappedValue.id)
                }) {
                    Label(L(.itemsAddApp), systemImage: "plus.app.fill")
                }
                .buttonStyle(.borderedProminent)
            }

            if groupBinding.wrappedValue.apps.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "app.dashed")
                        .font(.system(size: 34))
                        .foregroundColor(.secondary)
                    Text(L(.itemsEmptyTitle))
                        .fontWeight(.medium)
                    Text(L(.itemsEmptyHint))
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 30)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6]))
                        .foregroundColor(.secondary.opacity(0.35))
                )
                .onDrop(of: [.fileURL], isTargeted: nil) { providers in
                    handleDrop(providers: providers, groupID: groupBinding.wrappedValue.id)
                }
            } else {
                List {
                    ForEach(Array(groupBinding.wrappedValue.apps.enumerated()), id: \.element.id) { appIdx, app in
                        HStack(spacing: 10) {
                            Image(nsImage: LauncherStore.icon(for: app, size: 28))
                                .resizable()
                                .frame(width: 28, height: 28)

                            VStack(alignment: .leading, spacing: 2) {
                                TextField(L(.itemNamePlaceholder), text: Binding(
                                    get: { app.name },
                                    set: { newName in
                                        store.updateItem(groupID: groupID, itemID: app.id) { $0.name = newName }
                                    }
                                ))
                                .textFieldStyle(.plain)
                                .font(.body.weight(.medium))

                                if store.itemExists(app) {
                                    Text(app.path)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                        .lineLimit(1)
                                        .truncationMode(.middle)
                                } else {
                                    HStack(spacing: 4) {
                                        Text(L(.itemNotFound))
                                            .font(.caption2)
                                            .foregroundColor(.red)
                                        let dash = " — "
                                        Text(dash + app.path)
                                            .font(.caption2)
                                            .foregroundColor(.secondary)
                                            .lineLimit(1)
                                            .truncationMode(.middle)
                                        Button(L(.commonLocate)) {
                                            store.presentLocatePanel(groupID: groupID, itemID: app.id)
                                        }
                                        .buttonStyle(.borderless)
                                        .font(.caption2)
                                    }
                                }
                            }

                            Spacer()

                            if app.kind == .url {
                                Button(action: {
                                    linkSheet = LinkSheetContext(groupID: groupID, itemID: app.id, name: app.name, urlString: app.path)
                                }) {
                                    Image(systemName: "pencil")
                                }
                                .buttonStyle(.borderless)
                                .help(L(.itemEditLink))
                            }

                            Button(action: {
                                store.moveItem(inGroup: groupID, at: appIdx, direction: -1)
                            }) {
                                Image(systemName: "arrow.up")
                            }
                            .buttonStyle(.borderless)
                            .disabled(appIdx == 0)
                            .help(L(.itemMoveUp))

                            Button(action: {
                                store.moveItem(inGroup: groupID, at: appIdx, direction: 1)
                            }) {
                                Image(systemName: "arrow.down")
                            }
                            .buttonStyle(.borderless)
                            .disabled(appIdx >= groupBinding.wrappedValue.apps.count - 1)
                            .help(L(.itemMoveDown))

                            Button(role: .destructive, action: {
                                store.removeItem(fromGroup: groupID, itemID: app.id)
                            }) {
                                Image(systemName: "trash")
                                    .foregroundColor(.red)
                            }
                            .buttonStyle(.borderless)
                            .help(L(.commonRemoveFromGroup))
                        }
                        .padding(.vertical, 4)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .onDrop(of: [.fileURL], isTargeted: nil) { providers in
                    handleDrop(providers: providers, groupID: groupBinding.wrappedValue.id)
                }

                Text(L(.itemsTip))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(16)
    }

    // MARK: - Tab 2: General & Menu Bar Settings

    private var generalSettingsTab: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                // 1. Language Box
                GroupBox(label: Label(L(.languageBox), systemImage: "globe")) {
                    HStack(spacing: 12) {
                        Text(L(.languageLabel))
                        Picker("", selection: $loc.language) {
                            ForEach(AppLanguage.allCases) { lang in
                                Text(lang.displayName).tag(lang)
                            }
                        }
                        .pickerStyle(.menu)
                        .frame(width: 260)
                        Spacer()
                    }
                    .padding(10)
                }

                // 2. Menu Bar Icon Box
                GroupBox(label: Label(L(.statusBarBox), systemImage: "menubar.rectangle")) {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(spacing: 12) {
                            Text(L(.statusBarKindLabel))
                                .frame(width: 120, alignment: .trailing)
                            Picker("", selection: $store.config.statusBar.iconKind) {
                                Text(L(.statusBarKindSF)).tag(IconKind.sfSymbol)
                                Text(L(.statusBarKindEmoji)).tag(IconKind.emoji)
                                Text(L(.statusBarKindCustom)).tag(IconKind.customImage)
                            }
                            .pickerStyle(.segmented)
                        }

                        if store.config.statusBar.iconKind == .sfSymbol {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack(alignment: .top, spacing: 12) {
                                    Text(L(.statusBarPresets))
                                        .frame(width: 120, alignment: .trailing)
                                    LazyVGrid(columns: Array(repeating: GridItem(.fixed(32), spacing: 6), count: 10), spacing: 6) {
                                        ForEach(popularSymbols, id: \.self) { sym in
                                            Button(action: {
                                                store.config.statusBar.sfSymbolName = sym
                                            }) {
                                                Image(systemName: sym)
                                                    .frame(width: 26, height: 26)
                                                    .background(
                                                        store.config.statusBar.sfSymbolName == sym
                                                            ? Color.accentColor.opacity(0.25)
                                                            : Color.clear
                                                    )
                                                    .cornerRadius(6)
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                }

                                HStack(spacing: 12) {
                                    Text(L(.statusBarCustomSF))
                                        .frame(width: 120, alignment: .trailing)
                                    TextField("square.grid.2x2.fill", text: $store.config.statusBar.sfSymbolName)
                                        .textFieldStyle(.roundedBorder)
                                        .frame(width: 220)
                                }
                            }
                        } else if store.config.statusBar.iconKind == .emoji {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack(spacing: 12) {
                                    Text(L(.statusBarPresets))
                                        .frame(width: 120, alignment: .trailing)
                                    HStack(spacing: 6) {
                                        ForEach(popularEmojis, id: \.self) { emo in
                                            Button(action: {
                                                store.config.statusBar.emoji = emo
                                            }) {
                                                Text(emo)
                                                    .font(.title3)
                                                    .padding(4)
                                                    .background(
                                                        store.config.statusBar.emoji == emo
                                                            ? Color.accentColor.opacity(0.25)
                                                            : Color.clear
                                                    )
                                                    .cornerRadius(6)
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                }

                                HStack(spacing: 12) {
                                    Text(L(.statusBarCustomEmoji))
                                        .frame(width: 120, alignment: .trailing)
                                    TextField("🚀", text: $store.config.statusBar.emoji)
                                        .textFieldStyle(.roundedBorder)
                                        .frame(width: 60)
                                }
                            }
                        } else if store.config.statusBar.iconKind == .customImage {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack(spacing: 10) {
                                    TextField(L(.statusBarImagePathPlaceholder), text: $store.config.statusBar.customImagePath)
                                        .textFieldStyle(.roundedBorder)
                                    Button(L(.statusBarChooseImage)) {
                                        pickCustomStatusBarImage()
                                    }
                                }

                                HStack(spacing: 10) {
                                    Button(action: {
                                        store.config.statusBar.customImagePath = "bundle:target_menubar_color_light.png"
                                        store.config.statusBar.customImageIsTemplate = false
                                    }) {
                                        HStack(spacing: 6) {
                                            Image(systemName: "circle.circle.fill")
                                                .foregroundColor(.red)
                                            Text(L(.statusBarPresetTargetColor))
                                        }
                                    }

                                    Button(action: {
                                        store.config.statusBar.customImagePath = "bundle:target_menubar_template.png"
                                        store.config.statusBar.customImageIsTemplate = true
                                    }) {
                                        HStack(spacing: 6) {
                                            Image(systemName: "circle.circle")
                                            Text(L(.statusBarPresetTargetTemplate))
                                        }
                                    }
                                }

                                Toggle(L(.statusBarTemplateToggle), isOn: $store.config.statusBar.customImageIsTemplate)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .padding(10)
                }

                // 3. System & Startup Box
                GroupBox(label: Label(L(.systemBox), systemImage: "power")) {
                    VStack(alignment: .leading, spacing: 10) {
                        Toggle(L(.launchAtLoginToggle), isOn: Binding(
                            get: { login.isEnabled },
                            set: { v in
                                if let err = login.setEnabled(v) {
                                    Alerts.info(title: L(.launchErrorTitle), message: err, style: .warning)
                                }
                            }
                        ))

                        if login.requiresApproval {
                            HStack(spacing: 8) {
                                Text(L(.launchRequiresApproval))
                                    .font(.caption)
                                    .foregroundColor(.orange)
                                Button(L(.launchOpenLoginItems)) {
                                    login.openLoginItemsSettings()
                                }
                                .font(.caption)
                            }
                        }

                        Divider()

                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "hand.draw.fill")
                                .foregroundColor(.accentColor)
                                .font(.title3)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(L(.tipReorderTitle))
                                    .fontWeight(.semibold)
                                Text(L(.tipReorderBody))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .padding(10)
                }

                // 4. Backup Box
                GroupBox(label: Label(L(.backupBox), systemImage: "externaldrive")) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(L(.backupDescription))
                            .font(.caption)
                            .foregroundColor(.secondary)

                        HStack(spacing: 12) {
                            Button(action: {
                                BackupManager.exportBackup(store: store)
                            }) {
                                Label(L(.backupExport), systemImage: "square.and.arrow.up")
                            }

                            Button(action: {
                                BackupManager.importBackup(store: store)
                            }) {
                                Label(L(.backupImport), systemImage: "square.and.arrow.down")
                            }
                        }
                    }
                    .padding(10)
                }
            }
            .padding(20)
        }
    }

    // MARK: - Helpers

    @ViewBuilder
    private func groupIconPreview(group: AppGroup) -> some View {
        switch group.iconKind {
        case .sfSymbol:
            Image(systemName: group.iconValue.isEmpty ? "folder.fill" : group.iconValue)
                .font(.system(size: 13))
                .foregroundColor(.secondary)
        case .emoji:
            Text(group.iconValue.isEmpty ? "📁" : group.iconValue)
                .font(.system(size: 13))
        case .none, .customImage:
            Image(systemName: "folder")
                .font(.system(size: 13))
                .foregroundColor(.secondary)
        }
    }

    private func pickApplications(forGroup groupID: UUID) {
        let panel = NSOpenPanel()
        panel.title = L(.panelChooseApps)
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowedContentTypes = [.applicationBundle, .application]

        if panel.runModal() == .OK {
            for url in panel.urls {
                store.addFileItem(toGroup: groupID, url: url)
            }
        }
    }

    private func pickFolders(forGroup groupID: UUID) {
        let panel = NSOpenPanel()
        panel.title = L(.panelChooseFolders)
        panel.directoryURL = FileManager.default.homeDirectoryForCurrentUser
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.treatsFilePackagesAsDirectories = false

        if panel.runModal() == .OK {
            for url in panel.urls {
                store.addFileItem(toGroup: groupID, url: url)
            }
        }
    }

    private func pickCustomStatusBarImage() {
        let panel = NSOpenPanel()
        panel.title = L(.panelChooseMenuBarIcon)
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowedContentTypes = [.image, .png, .jpeg, .svg]

        if panel.runModal() == .OK, let url = panel.url {
            store.config.statusBar.customImagePath = url.path
        }
    }

    private func handleDrop(providers: [NSItemProvider], groupID: UUID) -> Bool {
        var handled = false
        for provider in providers {
            if provider.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) {
                handled = true
                provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, _ in
                    guard let data = item as? Data,
                          let url = URL(dataRepresentation: data, relativeTo: nil) else { return }
                    DispatchQueue.main.async {
                        store.addFileItem(toGroup: groupID, url: url)
                    }
                }
            }
        }
        return handled
    }
}
