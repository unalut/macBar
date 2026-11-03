import Foundation
enum L10nKey: String, CaseIterable {
    case menuNoGroups
    case groupUnnamed
    case menuGroupEmpty
    case menuItemMissingSuffix
    case menuAbout
    case menuSettings
    case menuQuit
    case windowSettingsTitle
    case mainMenuSettings
    case mainMenuCloseWindow
    case mainMenuEdit
    case mainMenuUndo
    case mainMenuRedo
    case mainMenuCut
    case mainMenuCopy
    case mainMenuPaste
    case mainMenuSelectAll
    case commonOK
    case commonCancel
    case commonAdd
    case commonSave
    case commonClose
    case commonLocate
    case commonRemoveFromGroup
    case missingAlertTitle
    case missingAlertMessage
    case locatePanelTitle
    case openLinkFailed
    case tabGroups
    case tabGeneral
    case tabAbout
    case groupsHeader
    case groupsNew
    case groupsMoveUp
    case groupsMoveDown
    case groupsDelete
    case groupsEmptySelection
    case groupsCreate
    case groupSettings
    case groupNameLabel
    case groupNamePlaceholder
    case groupIconLabel
    case iconKindSystem
    case iconKindEmoji
    case iconKindNone
    case groupPickIcon
    case groupSFSymbolName
    case groupPickEmoji
    case itemsHeader
    case itemsAddFolder
    case itemsAddApp
    case itemsAddLink
    case itemsEmptyTitle
    case itemsEmptyHint
    case itemNamePlaceholder
    case itemMoveUp
    case itemMoveDown
    case itemNotFound
    case itemEditLink
    case itemsTip
    case panelChooseApps
    case panelChooseFolders
    case linkSheetAddTitle
    case linkSheetEditTitle
    case linkNameLabel
    case linkNamePlaceholder
    case linkURLLabel
    case linkURLPlaceholder
    case linkInvalidURL
    case linkNameHint
    case languageBox
    case languageLabel
    case statusBarBox
    case statusBarKindLabel
    case statusBarKindSF
    case statusBarKindEmoji
    case statusBarKindCustom
    case statusBarPresets
    case statusBarCustomSF
    case statusBarCustomEmoji
    case statusBarImagePathPlaceholder
    case statusBarChooseImage
    case statusBarPresetTargetColor
    case statusBarPresetTargetTemplate
    case statusBarTemplateToggle
    case panelChooseMenuBarIcon
    case systemBox
    case launchAtLoginToggle
    case launchRequiresApproval
    case launchOpenLoginItems
    case launchErrorTitle
    case tipReorderTitle
    case tipReorderBody
    case backupBox
    case backupDescription
    case backupExport
    case backupImport
    case backupExportPanelTitle
    case backupImportPanelTitle
    case backupExportSuccess
    case backupExportFailed
    case backupImportConfirmTitle
    case backupImportConfirmMessage
    case backupImportReplace
    case backupImportInvalid
    case backupImportSuccess
    case backupImportMissingItems
    case aboutVersion
    case aboutTagline
    case aboutFeaturesHeader
    case aboutFeature1Title
    case aboutFeature1Desc
    case aboutFeature2Title
    case aboutFeature2Desc
    case aboutFeature3Title
    case aboutFeature3Desc
    case aboutFeature4Title
    case aboutFeature4Desc
    case aboutFeature5Title
    case aboutFeature5Desc
    case aboutInfoHeader
    case aboutDeveloper
    case aboutCompany
    case aboutWebsite
    case aboutPlatform
    case aboutOpenSettings
    case aboutCopyright
}

extension L10nKey {
    var en: String {
        switch self {
        case .menuNoGroups: return "No groups yet"
        case .groupUnnamed: return "Untitled Group"
        case .menuGroupEmpty: return "No items (add apps, folders or links in Settings)"
        case .menuItemMissingSuffix: return "(not found)"
        case .menuAbout: return "About MenuLauncher"
        case .menuSettings: return "Edit / Settings…"
        case .menuQuit: return "Quit"
        case .windowSettingsTitle: return "MenuLauncher — Groups & Settings"
        case .mainMenuSettings: return "Settings…"
        case .mainMenuCloseWindow: return "Close Window"
        case .mainMenuEdit: return "Edit"
        case .mainMenuUndo: return "Undo"
        case .mainMenuRedo: return "Redo"
        case .mainMenuCut: return "Cut"
        case .mainMenuCopy: return "Copy"
        case .mainMenuPaste: return "Paste"
        case .mainMenuSelectAll: return "Select All"
        case .commonOK: return "OK"
        case .commonCancel: return "Cancel"
        case .commonAdd: return "Add"
        case .commonSave: return "Save"
        case .commonClose: return "Close"
        case .commonLocate: return "Locate…"
        case .commonRemoveFromGroup: return "Remove from Group"
        case .missingAlertTitle: return "“%@” could not be found"
        case .missingAlertMessage: return "The item may have been moved, renamed or deleted.\n\nLast known location:\n%@"
        case .locatePanelTitle: return "Locate “%@”"
        case .openLinkFailed: return "Could not open the link:\n%@"
        case .tabGroups: return "Groups & Items"
        case .tabGeneral: return "Menu Bar & General"
        case .tabAbout: return "About"
        case .groupsHeader: return "GROUPS"
        case .groupsNew: return "New Group"
        case .groupsMoveUp: return "Move Group Up"
        case .groupsMoveDown: return "Move Group Down"
        case .groupsDelete: return "Delete Group"
        case .groupsEmptySelection: return "Select a group on the left to edit it, or create a new one."
        case .groupsCreate: return "Create New Group"
        case .groupSettings: return "Group Settings"
        case .groupNameLabel: return "Group Name:"
        case .groupNamePlaceholder: return "e.g. Work Apps"
        case .groupIconLabel: return "Group Icon:"
        case .iconKindSystem: return "System Icon"
        case .iconKindEmoji: return "Emoji"
        case .iconKindNone: return "No Icon"
        case .groupPickIcon: return "Choose Icon:"
        case .groupSFSymbolName: return "SF Symbol Name:"
        case .groupPickEmoji: return "Choose Emoji:"
        case .itemsHeader: return "Items in This Group (%@)"
        case .itemsAddFolder: return "Add Folder…"
        case .itemsAddApp: return "Add App…"
        case .itemsAddLink: return "Add Link…"
        case .itemsEmptyTitle: return "This group has no apps, folders or links yet."
        case .itemsEmptyHint: return "Click “Add App…”, “Add Folder…” or “Add Link…”, or drag apps and folders here from Finder."
        case .itemNamePlaceholder: return "Item Name"
        case .itemMoveUp: return "Move Up"
        case .itemMoveDown: return "Move Down"
        case .itemNotFound: return "Not found"
        case .itemEditLink: return "Edit Link"
        case .itemsTip: return "Tip: Click an item's name to change how it appears in the menu. You can also drag apps and folders here from Finder."
        case .panelChooseApps: return "Choose Apps to Add to the Group"
        case .panelChooseFolders: return "Choose Folders to Add to the Group"
        case .linkSheetAddTitle: return "Add Link"
        case .linkSheetEditTitle: return "Edit Link"
        case .linkNameLabel: return "Name:"
        case .linkNamePlaceholder: return "e.g. SUMA Website"
        case .linkURLLabel: return "URL:"
        case .linkURLPlaceholder: return "https://example.com"
        case .linkInvalidURL: return "Please enter a valid URL (e.g. https://example.com)."
        case .linkNameHint: return "If you leave the name empty, the website address is used."
        case .languageBox: return "Language"
        case .languageLabel: return "App Language:"
        case .statusBarBox: return "Menu Bar Icon (Status Bar)"
        case .statusBarKindLabel: return "Icon Type:"
        case .statusBarKindSF: return "System Icon (SF Symbol)"
        case .statusBarKindEmoji: return "Emoji / Text"
        case .statusBarKindCustom: return "Custom Image File (PNG/SVG)"
        case .statusBarPresets: return "Built-in System Icons:"
        case .statusBarCustomSF: return "Custom SF Symbol Name:"
        case .statusBarCustomEmoji: return "Custom Emoji or Short Text:"
        case .statusBarImagePathPlaceholder: return "Image file path…"
        case .statusBarChooseImage: return "Choose Image…"
        case .statusBarPresetTargetColor: return "Target (Red Dot)"
        case .statusBarPresetTargetTemplate: return "Target (Template)"
        case .statusBarTemplateToggle: return "Adapt automatically to light/dark menu bar (monochrome template)"
        case .panelChooseMenuBarIcon: return "Choose Menu Bar Icon"
        case .systemBox: return "System & Startup"
        case .launchAtLoginToggle: return "Launch at login"
        case .launchRequiresApproval: return "MenuLauncher needs your approval in System Settings › General › Login Items."
        case .launchOpenLoginItems: return "Open Login Items…"
        case .launchErrorTitle: return "Launch at login could not be changed"
        case .tipReorderTitle: return "Tip: Reordering in the Menu Bar"
        case .tipReorderBody: return "Hold ⌘ (Command) and drag the icon in the menu bar to move it to the position you prefer among the other status icons."
        case .backupBox: return "Backup"
        case .backupDescription: return "Save all groups, items and menu bar settings to a JSON file, or restore them from one."
        case .backupExport: return "Export Backup…"
        case .backupImport: return "Import Backup…"
        case .backupExportPanelTitle: return "Export Backup"
        case .backupImportPanelTitle: return "Import Backup"
        case .backupExportSuccess: return "Backup saved."
        case .backupExportFailed: return "The backup could not be saved:\n%@"
        case .backupImportConfirmTitle: return "Replace current configuration?"
        case .backupImportConfirmMessage: return "All current groups, items and menu bar settings will be replaced with the contents of “%@”. A safety copy of your current configuration will be kept."
        case .backupImportReplace: return "Replace"
        case .backupImportInvalid: return "This file is not a valid MenuLauncher backup."
        case .backupImportSuccess: return "Backup restored."
        case .backupImportMissingItems: return "%@ item(s) could not be found on this Mac. You can locate or remove them in Settings."
        case .aboutVersion: return "Version %@ (%@)"
        case .aboutTagline: return "A fast, handy menu bar launcher for macOS"
        case .aboutFeaturesHeader: return "KEY FEATURES"
        case .aboutFeature1Title: return "Fast & Lightweight Access"
        case .aboutFeature1Desc: return "Open your favorite apps, folders and links from the menu bar with a single click."
        case .aboutFeature2Title: return "Customizable Groups"
        case .aboutFeature2Desc: return "Organize your workspaces with SF Symbols, emoji or custom icons."
        case .aboutFeature3Title: return "Menu Bar Integration"
        case .aboutFeature3Desc: return "Move it anywhere in the menu bar with ⌘ and use your own logo."
        case .aboutFeature4Title: return "Launch at Login"
        case .aboutFeature4Desc: return "Ready in the background at every login, using almost no system resources."
        case .aboutFeature5Title: return "Backup & Restore"
        case .aboutFeature5Desc: return "Export your setup as a JSON file and restore it at any time."
        case .aboutInfoHeader: return "INFO & DEVELOPER"
        case .aboutDeveloper: return "Developer:"
        case .aboutCompany: return "Company:"
        case .aboutWebsite: return "Website:"
        case .aboutPlatform: return "Platform:"
        case .aboutOpenSettings: return "Open Settings…"
        case .aboutCopyright: return "© 2026 SUMA Berlin • Utku Ünal. All rights reserved."
        }
    }

    var tr: String {
        switch self {
        case .menuNoGroups: return "Henüz grup yok"
        case .groupUnnamed: return "İsimsiz Grup"
        case .menuGroupEmpty: return "Öğe yok (Ayarlar'dan uygulama, klasör veya bağlantı ekleyin)"
        case .menuItemMissingSuffix: return "(bulunamadı)"
        case .menuAbout: return "MenuLauncher Hakkında"
        case .menuSettings: return "Düzenle / Ayarlar…"
        case .menuQuit: return "Çıkış"
        case .windowSettingsTitle: return "MenuLauncher — Gruplar ve Ayarlar"
        case .mainMenuSettings: return "Ayarlar…"
        case .mainMenuCloseWindow: return "Pencereyi Kapat"
        case .mainMenuEdit: return "Düzen"
        case .mainMenuUndo: return "Geri Al"
        case .mainMenuRedo: return "Yinele"
        case .mainMenuCut: return "Kes"
        case .mainMenuCopy: return "Kopyala"
        case .mainMenuPaste: return "Yapıştır"
        case .mainMenuSelectAll: return "Tümünü Seç"
        case .commonOK: return "Tamam"
        case .commonCancel: return "Vazgeç"
        case .commonAdd: return "Ekle"
        case .commonSave: return "Kaydet"
        case .commonClose: return "Kapat"
        case .commonLocate: return "Konumunu Bul…"
        case .commonRemoveFromGroup: return "Gruptan Çıkar"
        case .missingAlertTitle: return "“%@” bulunamadı"
        case .missingAlertMessage: return "Öğe taşınmış, yeniden adlandırılmış veya silinmiş olabilir.\n\nSon bilinen konum:\n%@"
        case .locatePanelTitle: return "“%@” öğesinin konumunu seçin"
        case .openLinkFailed: return "Bağlantı açılamadı:\n%@"
        case .tabGroups: return "Gruplar ve Öğeler"
        case .tabGeneral: return "Menü Çubuğu & Genel"
        case .tabAbout: return "Hakkında"
        case .groupsHeader: return "GRUPLAR"
        case .groupsNew: return "Yeni Grup"
        case .groupsMoveUp: return "Grubu Yukarı Taşı"
        case .groupsMoveDown: return "Grubu Aşağı Taşı"
        case .groupsDelete: return "Grubu Sil"
        case .groupsEmptySelection: return "Düzenlemek için soldan bir grup seçin veya yeni grup oluşturun."
        case .groupsCreate: return "Yeni Grup Oluştur"
        case .groupSettings: return "Grup Ayarları"
        case .groupNameLabel: return "Grup Adı:"
        case .groupNamePlaceholder: return "Örn: İş Uygulamaları"
        case .groupIconLabel: return "Grup İkonu:"
        case .iconKindSystem: return "Sistem İkonu"
        case .iconKindEmoji: return "Emoji"
        case .iconKindNone: return "İkon Yok"
        case .groupPickIcon: return "İkon Seç:"
        case .groupSFSymbolName: return "SF Symbol Adı:"
        case .groupPickEmoji: return "Emoji Seç:"
        case .itemsHeader: return "Bu Gruptaki Öğeler (%@)"
        case .itemsAddFolder: return "Klasör Ekle…"
        case .itemsAddApp: return "Uygulama Ekle…"
        case .itemsAddLink: return "Bağlantı Ekle…"
        case .itemsEmptyTitle: return "Bu grupta henüz uygulama, klasör veya bağlantı yok."
        case .itemsEmptyHint: return "“Uygulama Ekle…”, “Klasör Ekle…” veya “Bağlantı Ekle…” butonlarına tıklayın ya da Finder'dan uygulama ve klasörleri buraya sürükleyip bırakın."
        case .itemNamePlaceholder: return "Öğe Adı"
        case .itemMoveUp: return "Yukarı Taşı"
        case .itemMoveDown: return "Aşağı Taşı"
        case .itemNotFound: return "Bulunamadı"
        case .itemEditLink: return "Bağlantıyı Düzenle"
        case .itemsTip: return "İpucu: Öğe adına tıklayarak menüde görünecek adını değiştirebilirsiniz. Finder'dan sürükleyip bırakarak da uygulama veya klasör ekleyebilirsiniz."
        case .panelChooseApps: return "Gruba Eklenecek Uygulamaları Seçin"
        case .panelChooseFolders: return "Gruba Eklenecek Klasörleri Seçin"
        case .linkSheetAddTitle: return "Bağlantı Ekle"
        case .linkSheetEditTitle: return "Bağlantıyı Düzenle"
        case .linkNameLabel: return "Ad:"
        case .linkNamePlaceholder: return "Örn: SUMA Web Sitesi"
        case .linkURLLabel: return "URL:"
        case .linkURLPlaceholder: return "https://example.com"
        case .linkInvalidURL: return "Lütfen geçerli bir URL girin (örn. https://example.com)."
        case .linkNameHint: return "Ad boş bırakılırsa web sitesi adresi kullanılır."
        case .languageBox: return "Dil"
        case .languageLabel: return "Uygulama Dili:"
        case .statusBarBox: return "Üst Menü Çubuğu İkonu (Status Bar)"
        case .statusBarKindLabel: return "İkon Türü:"
        case .statusBarKindSF: return "Sistem İkonu (SF Symbol)"
        case .statusBarKindEmoji: return "Emoji / Metin"
        case .statusBarKindCustom: return "Özel Görsel Dosyası (PNG/SVG)"
        case .statusBarPresets: return "Hazır Sistem İkonları:"
        case .statusBarCustomSF: return "Özel SF Symbol Adı:"
        case .statusBarCustomEmoji: return "Özel Emoji veya Kısa Metin:"
        case .statusBarImagePathPlaceholder: return "Görsel dosya yolu…"
        case .statusBarChooseImage: return "Görsel Seç…"
        case .statusBarPresetTargetColor: return "Hedef (Kırmızı Noktalı)"
        case .statusBarPresetTargetTemplate: return "Hedef (Şablon)"
        case .statusBarTemplateToggle: return "Menü çubuğu açık/koyu temasına otomatik uyarla (Siyah-Beyaz Şablon)"
        case .panelChooseMenuBarIcon: return "Menü Çubuğu İkonu Seçin"
        case .systemBox: return "Sistem ve Başlangıç"
        case .launchAtLoginToggle: return "Bilgisayar açıldığında otomatik başlat"
        case .launchRequiresApproval: return "MenuLauncher için Sistem Ayarları › Genel › Giriş Öğeleri bölümünden onay vermeniz gerekiyor."
        case .launchOpenLoginItems: return "Giriş Öğelerini Aç…"
        case .launchErrorTitle: return "Otomatik başlatma ayarı değiştirilemedi"
        case .tipReorderTitle: return "Menü Çubuğunda Sıralamayı Değiştirme İpucu"
        case .tipReorderBody: return "Klavyenizde ⌘ (Command) tuşuna basılı tutarak üst menü çubuğundaki ikonu fareyle sürükleyip sağdaki durum çubuğu ikonlarının en başına veya istediğiniz sıraya sabitleyebilirsiniz."
        case .backupBox: return "Yedekleme"
        case .backupDescription: return "Tüm grupları, öğeleri ve menü çubuğu ayarlarını bir JSON dosyasına kaydedin veya bir dosyadan geri yükleyin."
        case .backupExport: return "Yedeği Dışa Aktar…"
        case .backupImport: return "Yedeği İçe Aktar…"
        case .backupExportPanelTitle: return "Yedeği Dışa Aktar"
        case .backupImportPanelTitle: return "Yedeği İçe Aktar"
        case .backupExportSuccess: return "Yedek kaydedildi."
        case .backupExportFailed: return "Yedek kaydedilemedi:\n%@"
        case .backupImportConfirmTitle: return "Mevcut yapılandırma değiştirilsin mi?"
        case .backupImportConfirmMessage: return "Mevcut tüm gruplar, öğeler ve menü çubuğu ayarları “%@” dosyasının içeriğiyle değiştirilecek. Mevcut yapılandırmanızın bir güvenlik kopyası saklanacak."
        case .backupImportReplace: return "Değiştir"
        case .backupImportInvalid: return "Bu dosya geçerli bir MenuLauncher yedeği değil."
        case .backupImportSuccess: return "Yedek geri yüklendi."
        case .backupImportMissingItems: return "%@ öğe bu Mac'te bulunamadı. Ayarlar'dan konumlarını bulabilir veya silebilirsiniz."
        case .aboutVersion: return "Sürüm %@ (%@)"
        case .aboutTagline: return "macOS için pratik ve hızlı menü çubuğu başlatıcısı"
        case .aboutFeaturesHeader: return "ÖNE ÇIKAN ÖZELLİKLER"
        case .aboutFeature1Title: return "Hızlı ve Hafif Erişim"
        case .aboutFeature1Desc: return "Sık kullandığınız uygulamaları, klasörleri ve bağlantıları menü çubuğundan tek tıkla açın."
        case .aboutFeature2Title: return "Kişiselleştirilebilir Gruplar"
        case .aboutFeature2Desc: return "SF Symbols, Emoji veya özel simgelerle çalışma alanlarınızı kolayca kategorize edin."
        case .aboutFeature3Title: return "Menü Çubuğu Entegrasyonu"
        case .aboutFeature3Desc: return "⌘ tuşu ile menü çubuğunda istediğiniz sıraya taşıyabilir ve kendi logonuzu ekleyebilirsiniz."
        case .aboutFeature4Title: return "Sistem Açılışında Otomatik Başlatma"
        case .aboutFeature4Desc: return "Her oturum açılışında arka planda hazır bekler, sistem kaynağını neredeyse sıfır tüketir."
        case .aboutFeature5Title: return "Yedekleme ve Geri Yükleme"
        case .aboutFeature5Desc: return "Yapılandırmanızı JSON dosyası olarak dışa aktarın, istediğiniz zaman geri yükleyin."
        case .aboutInfoHeader: return "BİLGİ & GELİŞTİRİCİ"
        case .aboutDeveloper: return "Geliştirici:"
        case .aboutCompany: return "Firma:"
        case .aboutWebsite: return "Web Sitesi:"
        case .aboutPlatform: return "Platform:"
        case .aboutOpenSettings: return "Ayarları Aç…"
        case .aboutCopyright: return "© 2026 SUMA Berlin • Utku Ünal. Tüm hakları saklıdır."
        }
    }

    var de: String {
        switch self {
        case .menuNoGroups: return "Noch keine Gruppen"
        case .groupUnnamed: return "Unbenannte Gruppe"
        case .menuGroupEmpty: return "Keine Einträge (Apps, Ordner oder Links in den Einstellungen hinzufügen)"
        case .menuItemMissingSuffix: return "(nicht gefunden)"
        case .menuAbout: return "Über MenuLauncher"
        case .menuSettings: return "Bearbeiten / Einstellungen …"
        case .menuQuit: return "Beenden"
        case .windowSettingsTitle: return "MenuLauncher — Gruppen & Einstellungen"
        case .mainMenuSettings: return "Einstellungen …"
        case .mainMenuCloseWindow: return "Fenster schließen"
        case .mainMenuEdit: return "Bearbeiten"
        case .mainMenuUndo: return "Widerrufen"
        case .mainMenuRedo: return "Wiederholen"
        case .mainMenuCut: return "Ausschneiden"
        case .mainMenuCopy: return "Kopieren"
        case .mainMenuPaste: return "Einsetzen"
        case .mainMenuSelectAll: return "Alles auswählen"
        case .commonOK: return "OK"
        case .commonCancel: return "Abbrechen"
        case .commonAdd: return "Hinzufügen"
        case .commonSave: return "Sichern"
        case .commonClose: return "Schließen"
        case .commonLocate: return "Suchen …"
        case .commonRemoveFromGroup: return "Aus Gruppe entfernen"
        case .missingAlertTitle: return "„%@“ wurde nicht gefunden"
        case .missingAlertMessage: return "Das Objekt wurde möglicherweise verschoben, umbenannt oder gelöscht.\n\nLetzter bekannter Ort:\n%@"
        case .locatePanelTitle: return "„%@“ suchen"
        case .openLinkFailed: return "Der Link konnte nicht geöffnet werden:\n%@"
        case .tabGroups: return "Gruppen & Einträge"
        case .tabGeneral: return "Menüleiste & Allgemein"
        case .tabAbout: return "Über"
        case .groupsHeader: return "GRUPPEN"
        case .groupsNew: return "Neue Gruppe"
        case .groupsMoveUp: return "Gruppe nach oben"
        case .groupsMoveDown: return "Gruppe nach unten"
        case .groupsDelete: return "Gruppe löschen"
        case .groupsEmptySelection: return "Wähle links eine Gruppe zum Bearbeiten aus oder erstelle eine neue."
        case .groupsCreate: return "Neue Gruppe erstellen"
        case .groupSettings: return "Gruppeneinstellungen"
        case .groupNameLabel: return "Gruppenname:"
        case .groupNamePlaceholder: return "z. B. Arbeits-Apps"
        case .groupIconLabel: return "Gruppensymbol:"
        case .iconKindSystem: return "Systemsymbol"
        case .iconKindEmoji: return "Emoji"
        case .iconKindNone: return "Kein Symbol"
        case .groupPickIcon: return "Symbol wählen:"
        case .groupSFSymbolName: return "SF-Symbol-Name:"
        case .groupPickEmoji: return "Emoji wählen:"
        case .itemsHeader: return "Einträge in dieser Gruppe (%@)"
        case .itemsAddFolder: return "Ordner hinzufügen …"
        case .itemsAddApp: return "App hinzufügen …"
        case .itemsAddLink: return "Link hinzufügen …"
        case .itemsEmptyTitle: return "Diese Gruppe enthält noch keine Apps, Ordner oder Links."
        case .itemsEmptyHint: return "Klicke auf „App hinzufügen …“, „Ordner hinzufügen …“ oder „Link hinzufügen …“ oder ziehe Apps und Ordner aus dem Finder hierher."
        case .itemNamePlaceholder: return "Name des Eintrags"
        case .itemMoveUp: return "Nach oben"
        case .itemMoveDown: return "Nach unten"
        case .itemNotFound: return "Nicht gefunden"
        case .itemEditLink: return "Link bearbeiten"
        case .itemsTip: return "Tipp: Klicke auf den Namen eines Eintrags, um zu ändern, wie er im Menü angezeigt wird. Du kannst Apps und Ordner auch aus dem Finder hierher ziehen."
        case .panelChooseApps: return "Apps zum Hinzufügen zur Gruppe auswählen"
        case .panelChooseFolders: return "Ordner zum Hinzufügen zur Gruppe auswählen"
        case .linkSheetAddTitle: return "Link hinzufügen"
        case .linkSheetEditTitle: return "Link bearbeiten"
        case .linkNameLabel: return "Name:"
        case .linkNamePlaceholder: return "z. B. SUMA-Website"
        case .linkURLLabel: return "URL:"
        case .linkURLPlaceholder: return "https://example.com"
        case .linkInvalidURL: return "Bitte gib eine gültige URL ein (z. B. https://example.com)."
        case .linkNameHint: return "Wenn du den Namen leer lässt, wird die Webadresse verwendet."
        case .languageBox: return "Sprache"
        case .languageLabel: return "App-Sprache:"
        case .statusBarBox: return "Menüleistensymbol (Statusleiste)"
        case .statusBarKindLabel: return "Symboltyp:"
        case .statusBarKindSF: return "Systemsymbol (SF Symbol)"
        case .statusBarKindEmoji: return "Emoji / Text"
        case .statusBarKindCustom: return "Eigene Bilddatei (PNG/SVG)"
        case .statusBarPresets: return "Integrierte Systemsymbole:"
        case .statusBarCustomSF: return "Eigener SF-Symbol-Name:"
        case .statusBarCustomEmoji: return "Eigenes Emoji oder kurzer Text:"
        case .statusBarImagePathPlaceholder: return "Pfad zur Bilddatei …"
        case .statusBarChooseImage: return "Bild auswählen …"
        case .statusBarPresetTargetColor: return "Zielscheibe (roter Punkt)"
        case .statusBarPresetTargetTemplate: return "Zielscheibe (Vorlage)"
        case .statusBarTemplateToggle: return "Automatisch an helle/dunkle Menüleiste anpassen (einfarbige Vorlage)"
        case .panelChooseMenuBarIcon: return "Menüleistensymbol auswählen"
        case .systemBox: return "System & Start"
        case .launchAtLoginToggle: return "Beim Anmelden automatisch starten"
        case .launchRequiresApproval: return "MenuLauncher benötigt deine Freigabe unter Systemeinstellungen › Allgemein › Anmeldeobjekte."
        case .launchOpenLoginItems: return "Anmeldeobjekte öffnen …"
        case .launchErrorTitle: return "„Beim Anmelden starten“ konnte nicht geändert werden"
        case .tipReorderTitle: return "Tipp: Reihenfolge in der Menüleiste ändern"
        case .tipReorderBody: return "Halte die ⌘-Taste (Befehlstaste) gedrückt und ziehe das Symbol in der Menüleiste an die gewünschte Position zwischen den anderen Statussymbolen."
        case .backupBox: return "Sicherung"
        case .backupDescription: return "Sichere alle Gruppen, Einträge und Menüleisten-Einstellungen in einer JSON-Datei oder stelle sie daraus wieder her."
        case .backupExport: return "Sicherung exportieren …"
        case .backupImport: return "Sicherung importieren …"
        case .backupExportPanelTitle: return "Sicherung exportieren"
        case .backupImportPanelTitle: return "Sicherung importieren"
        case .backupExportSuccess: return "Sicherung gespeichert."
        case .backupExportFailed: return "Die Sicherung konnte nicht gespeichert werden:\n%@"
        case .backupImportConfirmTitle: return "Aktuelle Konfiguration ersetzen?"
        case .backupImportConfirmMessage: return "Alle aktuellen Gruppen, Einträge und Menüleisten-Einstellungen werden durch den Inhalt von „%@“ ersetzt. Eine Sicherheitskopie deiner aktuellen Konfiguration wird aufbewahrt."
        case .backupImportReplace: return "Ersetzen"
        case .backupImportInvalid: return "Diese Datei ist keine gültige MenuLauncher-Sicherung."
        case .backupImportSuccess: return "Sicherung wiederhergestellt."
        case .backupImportMissingItems: return "%@ Einträge wurden auf diesem Mac nicht gefunden. Du kannst sie in den Einstellungen suchen oder entfernen."
        case .aboutVersion: return "Version %@ (%@)"
        case .aboutTagline: return "Ein schneller, praktischer Menüleisten-Launcher für macOS"
        case .aboutFeaturesHeader: return "WICHTIGSTE FUNKTIONEN"
        case .aboutFeature1Title: return "Schneller & schlanker Zugriff"
        case .aboutFeature1Desc: return "Öffne deine Lieblings-Apps, -Ordner und -Links mit einem Klick aus der Menüleiste."
        case .aboutFeature2Title: return "Anpassbare Gruppen"
        case .aboutFeature2Desc: return "Organisiere deine Arbeitsbereiche mit SF Symbols, Emojis oder eigenen Symbolen."
        case .aboutFeature3Title: return "Menüleisten-Integration"
        case .aboutFeature3Desc: return "Verschiebe das Symbol mit ⌘ an jede Stelle der Menüleiste und verwende dein eigenes Logo."
        case .aboutFeature4Title: return "Start beim Anmelden"
        case .aboutFeature4Desc: return "Bei jeder Anmeldung im Hintergrund bereit – bei nahezu null Ressourcenverbrauch."
        case .aboutFeature5Title: return "Sichern & Wiederherstellen"
        case .aboutFeature5Desc: return "Exportiere deine Konfiguration als JSON-Datei und stelle sie jederzeit wieder her."
        case .aboutInfoHeader: return "INFO & ENTWICKLER"
        case .aboutDeveloper: return "Entwickler:"
        case .aboutCompany: return "Firma:"
        case .aboutWebsite: return "Website:"
        case .aboutPlatform: return "Plattform:"
        case .aboutOpenSettings: return "Einstellungen öffnen …"
        case .aboutCopyright: return "© 2026 SUMA Berlin • Utku Ünal. Alle Rechte vorbehalten."
        }
    }
}
