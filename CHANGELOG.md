# Changelog

All notable changes to MenuLauncher are documented in this file.

## 2.0.0 (2026-11)

### Features & Enhancements
- **Multi-language Support (EN / TR / DE)**:
  - Complete localized UI in English, Turkish, and German (using informal "du" macOS convention).
  - Built-in live language switcher in Settings with instant UI and menu bar updates (no restart required).
  - Default language and default sample workspace groups are set to English.
- **Link (URL) Items**:
  - Add web bookmarks and URLs directly to any group with smart validation, normalization, and custom or host-based naming.
  - Dedicated link modal sheet for adding and editing links.
  - Links open in default browser with automatic browser icon resolution.
- **Missing & Moved Item Detection and Auto-Repair**:
  - Detects moved applications via bundle identifiers and automatically updates paths.
  - Visual indicators (⚠️ not found) in menu and settings for deleted or missing items.
  - Interactive Locate & Remove dialogs to easily remap or clean up orphaned entries.
- **JSON Backup Export & Import**:
  - Export full workspace configurations, groups, and status bar settings to timestamped JSON files.
  - Validated backup import with automatic safety backup creation (`config.before-import-*.json`) before replacing settings.
- **Modern Launch at Login (`SMAppService`)**:
  - Native integration with macOS Service Management (`SMAppService.mainApp`).
  - Seamless migration removing legacy LaunchAgent plists while preserving user preferences.
  - System Settings approval status detection and deep link.
- **Safe Configuration Storage & Tolerant Migration**:
  - Debounced atomic configuration writes (300ms) and graceful termination saves.
  - Automatic corruption recovery: backs up unreadable files to `config.corrupt-*.json` rather than overwriting.
  - Schema versioning (v2) with backwards compatibility for v1 configurations.
  - Bundle-relative status bar preset icon resolution (`bundle:` prefix).
- **Cleanup & Organization**:
  - Removed deprecated design assets and unused scripts.
  - Moved app icon rendering script to `tools/render_target_icon.swift`.

---

## 1.0.x

- **Menu Icon Visibility** (`eeb890a`): Resolved an issue where group SF Symbols and application icons could disappear on modern macOS releases (macOS 15/27+) due to AppKit's default `preferredImageVisibility` behavior (`.automatic`). Enforced visible icon rendering dynamically across all macOS versions using safe runtime dispatch.
- **Universal 2 Binary Support** (`91adffb`): Enhanced `build.sh` to compile Universal Binaries (`arm64` + `x86_64`) by default with `lipo`, with optional targets for single architectures.
