# MenuLauncher (macBar)

A sleek, lightweight, and customizable macOS menu bar application designed to organize and quickly launch your favorite apps, folders, and developer tools right from the top menu bar.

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
  <em>Intuitive configuration window for organizing groups, icons, apps, and folders</em>
</p>

---

## ✨ Features

- **⚡ Fast & Lightweight**: Lives discreetly in your menu bar (`LSUIElement`), responding instantly without docking or cluttering your screen.
- **📂 Categorized Workspaces**: Group your tools into logical categories (e.g. *Quick Access*, *Development*, *AI Tools*, *Office*, etc.).
- **🎨 Rich Icon Options**:
  - **SF Symbols**: Choose from built-in curated Apple SF Symbols or type any custom symbol name.
  - **Emojis**: Pick any emoji to visually distinguish categories.
  - **Custom Images & Logos**: Support for custom image files (with monochrome template mode or full-color rendering).
- **🖱️ Drag & Drop Support**: Add applications and directories by dragging them directly from Finder into the settings window.
- **✏️ In-Place Renaming & Reordering**: Reorder groups and items with dedicated controls, or click any item name to give it a custom label.
- **🎯 Menu Bar Customization**:
  - Set your preferred menu bar icon (SF Symbol, Emoji, or custom icon).
  - Native status bar persistence: hold `⌘ (Command)` and drag to reorder its position among other menu bar icons.
- **🚀 Launch at Login**: Option to automatically start MenuLauncher upon system login via modern macOS `SMAppService`.
- **⌨️ Keyboard Shortcuts**:
  - `⌘ ,` Open Settings & Groups window
  - `⌘ Q` Quit MenuLauncher

---

## 🛠️ System Requirements

- **macOS**: 13.0 (macOS Ventura) or later
- **Architecture**: Apple Silicon (M1/M2/M3/M4) & Intel x86_64
- **Dependencies**: None (Uses native macOS frameworks: AppKit, SwiftUI, UniformTypeIdentifiers)

---

## 📦 Building and Running

You can compile and build `MenuLauncher.app` directly from source with the provided build script:

```bash
# Clone the repository
git clone git@github.com:unalut/macBar.git
cd macBar

# Compile and package the app
./build.sh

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

## 📝 Recent Fixes & Compatibility Notes

- **Universal macOS & Architecture Compatibility (Apple Silicon + Intel)**:
  - **Menu Icon Visibility**: Resolved an issue where group SF Symbols and application icons could disappear on modern macOS releases (macOS 15/27+) due to AppKit's default `preferredImageVisibility` behavior (`.automatic`). The app now dynamically enforces visible icon rendering at runtime across both modern releases and earlier versions (macOS 14 Sonoma / macOS 13 Ventura) using safe dynamic dispatch, avoiding missing symbol compile-time errors on older SDKs.
  - **Universal 2 Binary**: `./build.sh` now compiles a Universal Binary supporting both Apple Silicon (`arm64`) and Intel (`x86_64`) out of the box (`./build.sh universal`), with optional flags for single-architecture compilation (`./build.sh arm64` or `./build.sh x86_64`).

---

## 👨‍💻 Author & Credits

Developed with ❤️ by **Utku Ünal**  
**SUMA Berlin** — [www.sumaberlin.de](https://www.sumaberlin.de)

---

## 📄 License

Copyright (C) 2026 Utku Ünal, SUMA Berlin

This project is licensed under the [GNU General Public License v3.0 (GPL-3.0)](LICENSE).

> **Trademark & Branding Note:** The **SUMA Berlin** name, branding, and logo assets (including `Resources/suma_berlin_logo.png`) are the property of SUMA Berlin and are not covered by the GPL-3.0 code license.
