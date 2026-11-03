import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct SettingsView: View {
    @ObservedObject var store = LauncherStore.shared
    @State private var selectedGroupID: UUID?
    @State private var launchAtLogin = false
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
                    Label("Gruplar ve Uygulamalar", systemImage: "folder.badge.gearshape")
                }

            generalSettingsTab
                .tabItem {
                    Label("Menü Çubuğu & Genel", systemImage: "menubar.rectangle")
                }

            AboutView(isStandalone: false)
                .tabItem {
                    Label("Hakkında", systemImage: "info.circle")
                }
        }
        .frame(minWidth: 740, minHeight: 500)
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
                    Text("GRUPLAR")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                    Spacer()
                    Button(action: {
                        let newID = store.addGroup(name: L(.groupsNew))
                        selectedGroupID = newID
                    }) {
                        Label("Yeni Grup", systemImage: "plus")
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

                            Text(group.name.isEmpty ? "İsimsiz Grup" : group.name)
                                .fontWeight(.medium)
                                .lineLimit(1)

                            Spacer()

                            Text("\(group.apps.count)")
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
                        .help("Grubu Yukarı Taşı")

                        Button(action: { store.moveGroup(at: idx, direction: 1) }) {
                            Image(systemName: "arrow.down")
                        }
                        .disabled(idx >= store.config.groups.count - 1)
                        .help("Grubu Aşağı Taşı")

                        Spacer()

                        Button(role: .destructive, action: {
                            store.removeGroup(id: selID)
                            selectedGroupID = store.config.groups.first?.id
                        }) {
                            Image(systemName: "trash")
                                .foregroundColor(.red)
                        }
                        .help("Grubu Sil")
                    } else {
                        Spacer()
                    }
                }
                .padding(10)
            }
            .frame(minWidth: 220, idealWidth: 240, maxWidth: 280)

            // Right column: Selected group editor
            if let selID = selectedGroupID,
               store.group(id: selID) != nil {
                groupDetailEditor(groupID: selID)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "folder.badge.plus")
                        .font(.system(size: 40))
                        .foregroundColor(.secondary)
                    Text("Düzenlemek için soldan bir grup seçin veya yeni grup oluşturun.")
                        .foregroundColor(.secondary)
                    Button("Yeni Grup Oluştur") {
                        selectedGroupID = store.addGroup(name: L(.groupsNew))
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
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
            GroupBox(label: Label("Grup Ayarları", systemImage: "slider.horizontal.3")) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        Text("Grup Adı:")
                            .frame(width: 85, alignment: .trailing)
                        TextField("Örn: İş Uygulamaları", text: groupBinding.name)
                            .textFieldStyle(.roundedBorder)
                    }

                    HStack(spacing: 12) {
                        Text("Grup İkonu:")
                            .frame(width: 85, alignment: .trailing)
                        Picker("", selection: groupBinding.iconKind) {
                            Text("Sistem İkonu").tag(IconKind.sfSymbol)
                            Text("Emoji").tag(IconKind.emoji)
                            Text("İkon Yok").tag(IconKind.none)
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 280)
                    }

                    if groupBinding.wrappedValue.iconKind == .sfSymbol {
                        HStack(alignment: .top, spacing: 12) {
                            Text("İkon Seç:")
                                .frame(width: 85, alignment: .trailing)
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
                                    Text("SF Symbol Adı:")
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
                            Text("Emoji Seç:")
                                .frame(width: 85, alignment: .trailing)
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
                Text("Bu Gruptaki Öğeler (\(groupBinding.wrappedValue.apps.count))")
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
                    Label("Klasör Ekle...", systemImage: "folder.badge.plus")
                }
                .buttonStyle(.bordered)

                Button(action: {
                    pickApplications(forGroup: groupBinding.wrappedValue.id)
                }) {
                    Label("Uygulama Ekle...", systemImage: "plus.app.fill")
                }
                .buttonStyle(.borderedProminent)
            }

            if groupBinding.wrappedValue.apps.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "app.dashed")
                        .font(.system(size: 34))
                        .foregroundColor(.secondary)
                    Text("Bu grupta henüz uygulama veya klasör yok.")
                        .fontWeight(.medium)
                    Text("“Uygulama Ekle...” / “Klasör Ekle...” butonlarına tıklayın veya Finder'dan uygulama ve klasörleri buraya sürükleyip bırakın.")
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
                                TextField("Uygulama Adı", text: Binding(
                                    get: { app.name },
                                    set: { newName in
                                        store.updateItem(groupID: groupID, itemID: app.id) { $0.name = newName }
                                    }
                                ))
                                .textFieldStyle(.plain)
                                .font(.body.weight(.medium))

                                Text(app.path)
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                    .lineLimit(1)
                                    .truncationMode(.middle)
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
                            .help("Yukarı Taşı")

                            Button(action: {
                                store.moveItem(inGroup: groupID, at: appIdx, direction: 1)
                            }) {
                                Image(systemName: "arrow.down")
                            }
                            .buttonStyle(.borderless)
                            .disabled(appIdx >= groupBinding.wrappedValue.apps.count - 1)
                            .help("Aşağı Taşı")

                            Button(role: .destructive, action: {
                                store.removeItem(fromGroup: groupID, itemID: app.id)
                            }) {
                                Image(systemName: "trash")
                                    .foregroundColor(.red)
                            }
                            .buttonStyle(.borderless)
                            .help("Gruptan Çıkar")
                        }
                        .padding(.vertical, 4)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .onDrop(of: [.fileURL], isTargeted: nil) { providers in
                    handleDrop(providers: providers, groupID: groupBinding.wrappedValue.id)
                }

                Text("İpucu: Öğe adına tıklayarak menüde görünecek adını değiştirebilirsiniz. Finder'dan sürükleyip bırakarak da uygulama veya klasör ekleyebilirsiniz.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(16)
    }

    // MARK: - Tab 2: Status Bar & General Settings

    private var generalSettingsTab: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                GroupBox(label: Label("Üst Menü Çubuğu İkonu (Status Bar)", systemImage: "sparkles.rectangle.stack")) {
                    VStack(alignment: .leading, spacing: 14) {
                        Picker("İkon Türü:", selection: $store.config.statusBar.iconKind) {
                            Text("Sistem İkonu (SF Symbol)").tag(IconKind.sfSymbol)
                            Text("Emoji / Metin").tag(IconKind.emoji)
                            Text("Özel Görsel Dosyası (PNG/SVG)").tag(IconKind.customImage)
                        }
                        .pickerStyle(.segmented)

                        if store.config.statusBar.iconKind == .sfSymbol {
                            Text("Hazır Sistem İkonları:")
                                .font(.subheadline)
                                .foregroundColor(.secondary)

                            LazyVGrid(columns: Array(repeating: GridItem(.fixed(38), spacing: 8), count: 10), spacing: 8) {
                                ForEach(popularSymbols, id: \.self) { sym in
                                    Button(action: {
                                        store.config.statusBar.sfSymbolName = sym
                                    }) {
                                        Image(systemName: sym)
                                            .font(.system(size: 16))
                                            .frame(width: 34, height: 34)
                                            .background(
                                                store.config.statusBar.sfSymbolName == sym
                                                    ? Color.accentColor.opacity(0.25)
                                                    : Color.secondary.opacity(0.1)
                                            )
                                            .cornerRadius(8)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }

                            HStack {
                                Text("Özel SF Symbol Adı:")
                                TextField("square.grid.2x2.fill", text: $store.config.statusBar.sfSymbolName)
                                    .textFieldStyle(.roundedBorder)
                                    .frame(width: 220)
                            }
                        } else if store.config.statusBar.iconKind == .emoji {
                            HStack(spacing: 8) {
                                ForEach(popularEmojis, id: \.self) { emo in
                                    Button(action: {
                                        store.config.statusBar.emoji = emo
                                    }) {
                                        Text(emo)
                                            .font(.title2)
                                            .padding(6)
                                            .background(
                                                store.config.statusBar.emoji == emo
                                                    ? Color.accentColor.opacity(0.25)
                                                    : Color.secondary.opacity(0.1)
                                            )
                                            .cornerRadius(8)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            HStack {
                                Text("Özel Emoji veya Kısa Metin:")
                                TextField("🚀", text: $store.config.statusBar.emoji)
                                    .textFieldStyle(.roundedBorder)
                                    .frame(width: 120)
                            }
                        } else if store.config.statusBar.iconKind == .customImage {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    TextField("Görsel dosya yolu...", text: $store.config.statusBar.customImagePath)
                                        .textFieldStyle(.roundedBorder)
                                    Button("Görsel Seç...") {
                                        pickCustomStatusBarImage()
                                    }
                                }
                                HStack(spacing: 8) {
                                    Button(action: {
                                        if let path = Bundle.main.path(forResource: "target_menubar_color_light", ofType: "png") {
                                            store.config.statusBar.customImagePath = path
                                            store.config.statusBar.customImageIsTemplate = false
                                        } else {
                                            let fallback = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
                                                .appendingPathComponent("Resources/target_menubar_color_light.png").path
                                            store.config.statusBar.customImagePath = fallback
                                            store.config.statusBar.customImageIsTemplate = false
                                        }
                                    }) {
                                        Label("Hedef (Kırmızı Noktalı)", systemImage: "scope")
                                            .font(.caption)
                                    }
                                    .buttonStyle(.bordered)

                                    Button(action: {
                                        if let path = Bundle.main.path(forResource: "target_menubar_template", ofType: "png") {
                                            store.config.statusBar.customImagePath = path
                                            store.config.statusBar.customImageIsTemplate = true
                                        } else {
                                            let fallback = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
                                                .appendingPathComponent("Resources/target_menubar_template.png").path
                                            store.config.statusBar.customImagePath = fallback
                                            store.config.statusBar.customImageIsTemplate = true
                                        }
                                    }) {
                                        Label("Hedef (Şablon)", systemImage: "circle.circle")
                                            .font(.caption)
                                    }
                                    .buttonStyle(.bordered)
                                }
                                Toggle("Menü çubuğu açık/koyu temasına otomatik uyarla (Siyah-Beyaz Şablon)", isOn: $store.config.statusBar.customImageIsTemplate)
                            }
                        }
                    }
                    .padding(10)
                }

                GroupBox(label: Label("Sistem ve Başlangıç", systemImage: "power")) {
                    VStack(alignment: .leading, spacing: 10) {
                        Toggle("Bilgisayar açıldığında otomatik başlat (Launch at Login)", isOn: $launchAtLogin)

                        Divider()

                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "hand.draw.fill")
                                .foregroundColor(.accentColor)
                                .font(.title3)
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Menü Çubuğunda Sıralamayı Değiştirme İpucu")
                                    .fontWeight(.semibold)
                                Text("Klavyenizde ⌘ (Command) tuşuna basılı tutarak üst menü çubuğundaki ikonu fareyle sürükleyip sağdaki durum çubuğu ikonlarının en başına veya istediğiniz sıraya sabitleyebilirsiniz.")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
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
                .foregroundColor(.accentColor)
        case .emoji:
            Text(group.iconValue.isEmpty ? "📁" : group.iconValue)
        case .none, .customImage:
            Image(systemName: "folder")
                .foregroundColor(.secondary)
        }
    }

    private func pickApplications(forGroup groupID: UUID) {
        let panel = NSOpenPanel()
        panel.title = "Gruba Eklenecek Uygulamaları Seçin"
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
        panel.title = "Gruba Eklenecek Klasörleri Seçin"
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
        panel.title = "Menü Çubuğu İkonu Seçin"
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
