import Foundation
import Combine

enum AppLanguage: String, CaseIterable, Identifiable {
    case en, tr, de
    var id: String { rawValue }
    /// Shown in the language picker. Never translated.
    var displayName: String {
        switch self {
        case .en: return "English"
        case .tr: return "Türkçe"
        case .de: return "Deutsch"
        }
    }
}

final class Localizer: ObservableObject {
    static let shared = Localizer()
    private let defaultsKey = "appLanguage"

    @Published var language: AppLanguage {
        didSet { UserDefaults.standard.set(language.rawValue, forKey: defaultsKey) }
    }

    private init() {
        let stored = UserDefaults.standard.string(forKey: defaultsKey) ?? ""
        self.language = AppLanguage(rawValue: stored) ?? .en   // default: English
    }

    func string(_ key: L10nKey) -> String {
        switch language {
        case .en: return key.en
        case .tr: return key.tr
        case .de: return key.de
        }
    }
}

/// Global shorthand. All placeholders are %@; pass numbers as String(n).
func L(_ key: L10nKey, _ args: String...) -> String {
    let format = Localizer.shared.string(key)
    guard !args.isEmpty else { return format }
    return String(format: format, arguments: args.map { $0 as CVarArg })
}
