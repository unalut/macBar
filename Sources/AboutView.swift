import SwiftUI
import AppKit

extension Notification.Name {
    static let openSettingsRequested = Notification.Name("openSettingsRequested")
}

struct AboutView: View {
    var isStandalone: Bool = false

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }

    private var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                // MARK: - Header
                VStack(spacing: 10) {
                    appIconView
                        .frame(width: 80, height: 80)
                        .padding(.top, isStandalone ? 8 : 4)

                    VStack(spacing: 4) {
                        Text("MenuLauncher")
                            .font(.system(size: 22, weight: .bold, design: .rounded))

                        Text("Sürüm \(appVersion) (\(buildNumber))")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 3)
                            .background(Color.secondary.opacity(0.12))
                            .clipShape(Capsule())
                    }

                    Text("macOS için pratik ve hızlı menü çubuğu başlatıcısı")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                }

                Divider()
                    .padding(.horizontal, 12)

                // MARK: - Key Features
                VStack(alignment: .leading, spacing: 12) {
                    Text("ÖNE ÇIKAN ÖZELLİKLER")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)

                    featureRow(
                        icon: "bolt.fill",
                        color: .yellow,
                        title: "Hızlı ve Hafif Erişim",
                        description: "Sık kullandığınız uygulamaları ve klasörleri menü çubuğundan tek tıkla açın."
                    )

                    featureRow(
                        icon: "folder.fill.badge.gearshape",
                        color: .blue,
                        title: "Kişiselleştirilebilir Gruplar",
                        description: "SF Symbols, Emoji veya özel simgelerle çalışma alanlarınızı kolayca kategorize edin."
                    )

                    featureRow(
                        icon: "menubar.rectangle",
                        color: .purple,
                        title: "Menü Çubuğu Entegrasyonu",
                        description: "⌘ tuşu ile menü çubuğunda istediğiniz sıraya taşıyabilir ve kendi logonuzu ekleyebilirsiniz."
                    )

                    featureRow(
                        icon: "sparkles",
                        color: .orange,
                        title: "Sistem Açılışında Otomatik Başlatma",
                        description: "Her oturum açılışında arka planda hazır bekler, sistem kaynağını neredeyse sıfır tüketir."
                    )
                }
                .padding(14)
                .background(Color.secondary.opacity(0.06))
                .cornerRadius(12)

                // MARK: - App Details & Credits
                VStack(alignment: .leading, spacing: 10) {
                    Text("BİLGİ & GELİŞTİRİCİ")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)

                    HStack {
                        Text("Geliştirici:")
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("Utku Ünal")
                            .fontWeight(.medium)
                    }
                    .font(.footnote)

                    Divider()

                    HStack {
                        Text("Firma:")
                            .foregroundColor(.secondary)
                        Spacer()
                        HStack(spacing: 6) {
                            if let logo = sumaLogoImage {
                                Image(nsImage: logo)
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 13)
                                    .foregroundColor(.primary)
                            }
                            Text("SUMA Berlin")
                                .fontWeight(.medium)
                        }
                    }
                    .font(.footnote)

                    Divider()

                    HStack {
                        Text("Web Sitesi:")
                            .foregroundColor(.secondary)
                        Spacer()
                        Link(destination: URL(string: "https://www.sumaberlin.de")!) {
                            HStack(spacing: 4) {
                                Text("www.sumaberlin.de")
                                    .fontWeight(.medium)
                                Image(systemName: "arrow.up.right.square")
                                    .font(.caption2)
                            }
                        }
                    }
                    .font(.footnote)

                    Divider()

                    HStack {
                        Text("Platform:")
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("macOS 13.0+ (Native Swift & SwiftUI)")
                            .fontWeight(.medium)
                    }
                    .font(.footnote)
                }
                .padding(14)
                .background(Color.secondary.opacity(0.06))
                .cornerRadius(12)

                // MARK: - Footer Actions
                if isStandalone {
                    HStack(spacing: 12) {
                        Button("Ayarları Aç...") {
                            NotificationCenter.default.post(name: .openSettingsRequested, object: nil)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.regular)

                        Button("Kapat") {
                            NSApp.windows.first(where: { $0.title == "MenuLauncher Hakkında" })?.close()
                        }
                        .controlSize(.regular)
                        .keyboardShortcut(.cancelAction)
                    }
                    .padding(.top, 4)
                }

                Text("© 2026 SUMA Berlin • Utku Ünal. Tüm hakları saklıdır.")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .padding(.bottom, 8)
            }
            .padding(20)
        }
        .frame(minWidth: isStandalone ? 400 : nil, minHeight: isStandalone ? 460 : nil)
    }

    // MARK: - Helper Views

    private var sumaLogoImage: NSImage? {
        if let path = Bundle.main.path(forResource: "suma_berlin_logo", ofType: "png"),
           let img = NSImage(contentsOfFile: path) {
            img.isTemplate = true
            return img
        }
        let fallbackPath = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("Resources/suma_berlin_logo.png").path
        if let img = NSImage(contentsOfFile: fallbackPath) {
            img.isTemplate = true
            return img
        }
        return nil
    }

    private var appIconView: some View {
        Group {
            if let icon = NSApp.applicationIconImage {
                Image(nsImage: icon)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .shadow(color: Color.black.opacity(0.2), radius: 6, x: 0, y: 3)
            } else if let path = Bundle.main.path(forResource: "AppIcon", ofType: "icns"),
                      let icon = NSImage(contentsOfFile: path) {
                Image(nsImage: icon)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .shadow(color: Color.black.opacity(0.2), radius: 6, x: 0, y: 3)
            } else {
                Image(systemName: "square.grid.2x2.fill")
                    .resizable()
                    .scaledToFit()
                    .foregroundColor(.accentColor)
            }
        }
    }

    private func featureRow(icon: String, color: Color, title: String, description: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(color)
                .frame(width: 24, height: 24)
                .background(color.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)

                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
