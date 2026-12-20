# MenuLauncher (macBar)

<p align="center">
  <a href="https://github.com/unalut/macBar/releases/latest">
    <img src="https://img.shields.io/github/v/release/unalut/macBar?style=flat-square&color=blue" alt="Latest Release">
  </a>
  <img src="https://img.shields.io/badge/macOS-13.0%2B-black?style=flat-square&logo=apple" alt="macOS 13.0+">
  <img src="https://img.shields.io/badge/Architecture-Universal%20(Apple%20Silicon%20%26%20Intel)-success?style=flat-square" alt="Universal Binary">
  <img src="https://img.shields.io/badge/Swift-5.10-orange?style=flat-square&logo=swift" alt="Swift 5.10">
  <img src="https://img.shields.io/badge/Languages-EN%20%7C%20TR%20%7C%20DE-purple?style=flat-square" alt="Languages: EN | TR | DE">
  <a href="LICENSE">
    <img src="https://img.shields.io/badge/License-GPLv3-blue?style=flat-square" alt="GPLv3 License">
  </a>
</p>

A sleek, lightweight, and customizable macOS menu bar application designed to organize and quickly launch your favorite apps, folders, web links, and developer tools right from the top menu bar.

Built natively in Swift with SwiftUI & AppKit — no external dependencies, zero bloat, and near-zero background resource consumption.

---

## 📸 Screenshots

<p align="center">
  <img src="screenshots/menubar-preview.png" alt="MenuLauncher Menu Preview" width="520">
  <br>
  <em>Quick access menu with organized categories and direct application, folder, and link shortcuts</em>
</p>

<br>

<p align="center">
  <img src="screenshots/settings-preview.png" alt="MenuLauncher Settings Window" width="820">
  <br>
  <em>Intuitive configuration window for organizing groups, icons, apps, folders, and web links</em>
</p>

---

## ✨ Features

- **⚡ Fast & Lightweight**: Lives discreetly in your menu bar (`LSUIElement`), responding instantly without docking or cluttering your screen.
- **📂 Categorized Workspaces**: Group your tools into logical categories (e.g. *Quick Links*, *AI*, *Development*, *Obsidian*, etc.).
- **🌐 Web Links & URLs**: Add web links and bookmarks alongside applications and folders, with default browser icon integration.
- **🌍 Multi-Language Support**: Fully localized in **English**, **Türkçe**, and **Deutsch**, with instantaneous in-app language switching (no restart required).
- **🔍 Missing & Moved Item Detection**: Automatically repairs paths when applications are moved via bundle identifiers, and offers single-click **"Locate…"** or **"Remove"** options for missing items.
- **💾 JSON Backup & Restore**: Export your entire setup as a timestamped JSON file and restore it on any Mac at any time (with automatic safety backups before import).
- **🎨 Rich Icon Options**:
  - **SF Symbols**: Choose from curated Apple SF Symbols or type any custom symbol name.
  - **Emojis**: Pick any emoji to visually distinguish categories.
  - **Custom Images & Logos**: Support for custom image files (with monochrome template mode or full-color rendering).
- **🖱️ Drag & Drop Support**: Add applications and directories by dragging them directly from Finder into the settings window.
- **✏️ In-Place Renaming & Reordering**: Reorder groups and items with dedicated controls, or click any item name to give it a custom label.
- **🎯 Menu Bar Customization**:
  - Set your preferred menu bar icon (SF Symbol, Emoji, or custom icon).
  - Native status bar persistence: hold `⌘ (Command)` and drag to reorder its position among other menu bar icons.
- **🚀 Launch at Login**: Automatically start MenuLauncher upon system login via native macOS `SMAppService`.
- **⌨️ Keyboard Shortcuts**:
  - `⌘ ,` Open Groups & Settings window
  - `⌘ Q` Quit MenuLauncher

---

## 🛠️ System Requirements

- **macOS**: 13.0 (macOS Ventura) or later
- **Architecture**: Universal 2 Binary (Apple Silicon `arm64` & Intel `x86_64`)
- **Dependencies**: None (Uses native macOS frameworks: AppKit, SwiftUI, UniformTypeIdentifiers, ServiceManagement)

---

## 📥 Download & Installation

### Option 1: Download Pre-built Release (Recommended)

1. Download the latest **`MenuLauncher-v2.0.0-macOS-universal.zip`** from the [**Releases**](https://github.com/unalut/macBar/releases/latest) page.
2. Unzip the archive and drag **`MenuLauncher.app`** into your `/Applications` folder.
3. **First Launch (macOS Gatekeeper Note)**: Because MenuLauncher is a free, open-source project signed ad-hoc without a paid Apple Developer ID certificate, macOS may show an *"unidentified developer"* prompt on first launch. To open it:
   - **Right-click** (or Control-click) `MenuLauncher.app` in `/Applications` and select **Open**, or
   - Run the following command once in Terminal to clear the quarantine attribute:
     ```bash
     xattr -cr /Applications/MenuLauncher.app
     ```

### Option 2: Build from Source

You can compile and package `MenuLauncher.app` directly from source with the included build script:

```bash
# Clone the repository
git clone https://github.com/unalut/macBar.git
cd macBar

# Compile and package the Universal binary (arm64 + x86_64)
./build.sh

# Or compile for your native host architecture only
./build.sh native

# Launch MenuLauncher
open MenuLauncher.app
```

---

## ⚙️ Configuration & Data Storage

MenuLauncher persists user configurations and group definitions in JSON format under:

```
~/Library/Application Support/MenuLauncher/config.json
```

You can also export and import configurations anytime via **Settings → Menu Bar & General → Backup**.

---

## 📝 Changelog

See [CHANGELOG.md](CHANGELOG.md) for full version history and release notes.

---

## 💖 Support & Sponsorship

If any of my projects save you time or make your workflow better, consider supporting their development and maintenance as much as you want...

[**Sponsor @unalut on GitHub Sponsors**](https://github.com/sponsors/unalut)

You can also support the project by starring the repository, reporting bugs, or submitting PRs! Thanks in advance :)

---

## 👨‍💻 Author & Credits

Developed with ❤️ by **Utku Ünal**  
**SUMA Berlin** — [www.sumaberlin.de](https://www.sumaberlin.de)

---

## 📄 License

Copyright (C) 2026 Utku Ünal, SUMA Berlin

This project is licensed under the [GNU General Public License v3.0 (GPL-3.0)](LICENSE).

> **Trademark & Branding Note:** The **SUMA Berlin** name, branding, and logo assets (including `Resources/suma_berlin_logo.png`) are the property of SUMA Berlin and are not covered by the GPL-3.0 code license.
