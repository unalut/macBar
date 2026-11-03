# MenuLauncher (macBar)

A sleek, lightweight, and customizable macOS menu bar application designed to organize and quickly launch your favorite apps, folders, links, and developer tools right from the top menu bar.

Built natively in Swift with SwiftUI & AppKit — no external dependencies, zero bloat, and near-zero background resource consumption.

---

## 📸 Screenshots

<p align="center">
  <img src="screenshots/menubar-preview.png" alt="MenuLauncher Menu Preview" width="480">
  <br>
  <em>Quick access menu with organized categories and direct application shortcuts</em>
</p>

<br>

<p align="center">
  <img src="screenshots/settings-preview.png" alt="MenuLauncher Settings Window" width="750">
  <br>
  <em>Intuitive configuration window for organizing groups, icons, apps, folders, and links</em>
</p>

---

## ✨ Features

- **⚡ Fast & Lightweight**: Lives discreetly in your menu bar (`LSUIElement`), responding instantly without docking or cluttering your screen.
- **📂 Categorized Workspaces**: Group your tools into logical categories (e.g. *Quick Access*, *Development*, *AI Tools*, *Office*, etc.).
- **🌐 Web Links & URLs**: Add web links and bookmarks alongside applications and folders, with default browser icon integration.
- **🌍 Multi-Language Support**: Fully localized in **English**, **Türkçe**, and **Deutsch**, with instantaneous in-app language switching.
- **🔍 Missing & Moved Item Detection**: Automatically repairs paths when applications are moved, and offers single-click "Locate" or "Remove" options for missing items.
- **💾 JSON Backup & Restore**: Export your entire setup as a timestamped JSON file and restore it on any Mac at any time.
- **🎨 Rich Icon Options**:
  - **SF Symbols**: Choose from curated Apple SF Symbols or type any custom symbol name.
  - **Emojis**: Pick any emoji to visually distinguish categories.
  - **Custom Images & Logos**: Support for custom image files (with monochrome template mode or full-color rendering).
- **🖱️ Drag & Drop Support**: Add applications and directories by dragging them directly from Finder into the settings window.
- **✏️ In-Place Renaming & Reordering**: Reorder groups and items with dedicated controls, or click any item name to give it a custom label.
- **🎯 Menu Bar Customization**:
  - Set your preferred menu bar icon (SF Symbol, Emoji, or custom icon).
  - Native status bar persistence: hold `⌘ (Command)` and drag to reorder its position among other menu bar icons.
- **🚀 Launch at Login**: Option to automatically start MenuLauncher upon system login via macOS `SMAppService`.
- **⌨️ Keyboard Shortcuts**:
  - `⌘ ,` Open Settings & Groups window
  - `⌘ Q` Quit MenuLauncher

---

## 🛠️ System Requirements

- **macOS**: 13.0 (macOS Ventura) or later
- **Architecture**: Universal 2 Binary (Apple Silicon `arm64` & Intel `x86_64`)
- **Dependencies**: None (Uses native macOS frameworks: AppKit, SwiftUI, UniformTypeIdentifiers, ServiceManagement)

---

## 📦 Building and Running

You can compile and build `MenuLauncher.app` directly from source with the provided build script:

```bash
# Clone the repository
git clone git@github.com:unalut/macBar.git
cd macBar

# Compile and package the Universal binary
./build.sh

# Or compile for native host architecture
./build.sh native

# Launch MenuLauncher
open MenuLauncher.app
```

The build script uses `swiftc` to compile all source files into a standalone `.app` bundle, sets up the `Info.plist`, copies resources, and applies ad-hoc codesigning.

---

## ⚙️ Configuration & Data Storage

MenuLauncher persists user configurations and group definitions in JSON format under:

```
~/Library/Application Support/MenuLauncher/config.json
```

---

## 📝 Changelog

See [CHANGELOG.md](CHANGELOG.md) for full version history and release notes.

---

## 👨‍💻 Author & Credits

Developed with ❤️ by **Utku Ünal**  
**SUMA Berlin** — [www.sumaberlin.de](https://www.sumaberlin.de)

---

## 📄 License

Copyright (C) 2026 Utku Ünal, SUMA Berlin

This project is licensed under the [GNU General Public License v3.0 (GPL-3.0)](LICENSE).

> **Trademark & Branding Note:** The **SUMA Berlin** name, branding, and logo assets (including `Resources/suma_berlin_logo.png`) are the property of SUMA Berlin and are not covered by the GPL-3.0 code license.
