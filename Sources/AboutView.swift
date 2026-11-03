import SwiftUI
import AppKit

extension Notification.Name {
    static let openSettingsRequested = Notification.Name("openSettingsRequested")
}

struct AboutView: View {
    var isStandalone: Bool = false
    var onClose: (() -> Void)? = nil

    @ObservedObject private var loc = Localizer.shared

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "2.0.0"
    }

    private var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "2"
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

                        Text(L(.aboutVersion, appVersion, buildNumber))
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 3)
                            .background(Color.secondary.opacity(0.12))
                            .clipShape(Capsule())
                    }

                    Text(L(.aboutTagline))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                }

                Divider()
                    .padding(.horizontal, 12)

                // MARK: - Key Features
                VStack(alignment: .leading, spacing: 12) {
                    Text(L(.aboutFeaturesHeader))
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)

                    featureRow(
                        icon: "bolt.fill",
                        color: .yellow,
                        title: L(.aboutFeature1Title),
                        description: L(.aboutFeature1Desc)
                    )

                    featureRow(
                        icon: "folder.fill.badge.gearshape",
                        color: .blue,
                        title: L(.aboutFeature2Title),
                        description: L(.aboutFeature2Desc)
                    )

                    featureRow(
                        icon: "menubar.rectangle",
                        color: .purple,
                        title: L(.aboutFeature3Title),
                        description: L(.aboutFeature3Desc)
                    )

                    featureRow(
                        icon: "sparkles",
                        color: .orange,
                        title: L(.aboutFeature4Title),
                        description: L(.aboutFeature4Desc)
                    )

                    featureRow(
                        icon: "arrow.triangle.2.circlepath",
                        color: .green,
                        title: L(.aboutFeature5Title),
                        description: L(.aboutFeature5Desc)
                    )
                }
                .padding(14)
                .background(Color.secondary.opacity(0.06))
                .cornerRadius(12)

                // MARK: - App Details & Credits
                VStack(alignment: .leading, spacing: 10) {
                    Text(L(.aboutInfoHeader))
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)

                    HStack {
                        Text(L(.aboutDeveloper))
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("Utku Ünal")
                            .fontWeight(.medium)
                    }
                    .font(.footnote)

                    Divider()

                    HStack {
                        Text(L(.aboutCompany))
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
                        Text(L(.aboutWebsite))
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
                        Text(L(.aboutPlatform))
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
                        Button(L(.aboutOpenSettings)) {
                            NotificationCenter.default.post(name: .openSettingsRequested, object: nil)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.regular)

                        Button(L(.commonClose)) {
                            onClose?()
                        }
                        .controlSize(.regular)
                        .keyboardShortcut(.cancelAction)
                    }
                    .padding(.top, 4)
                }

                Text(L(.aboutCopyright))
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
