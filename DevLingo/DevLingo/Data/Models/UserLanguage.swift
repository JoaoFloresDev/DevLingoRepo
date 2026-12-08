import Foundation

/// Supported user languages (all learning English).
enum UserLanguage: String, Codable, CaseIterable, Identifiable {
    case ptBR = "pt-BR"
    case es = "es"
    case fr = "fr"
    case de = "de"
    case it = "it"

    var id: String { rawValue }

    /// Translation language picked from the device languages (first supported one in
    /// `Locale.preferredLanguages`), falling back to pt-BR. Replaces the old onboarding
    /// question; the user can still change it in Profile.
    static var deviceDefault: UserLanguage {
        for identifier in Locale.preferredLanguages {
            let code = Locale(identifier: identifier).language.languageCode?.identifier ?? ""
            switch code {
            case "pt": return .ptBR
            case "es": return .es
            case "fr": return .fr
            case "de": return .de
            case "it": return .it
            default: continue
            }
        }
        return .ptBR
    }

    /// BCP 47 language code for translations.
    var code: String { rawValue }

    /// Display name in the language itself.
    var nativeName: String {
        switch self {
        case .ptBR: return "Português (Brasil)"
        case .es: return "Español"
        case .fr: return "Français"
        case .de: return "Deutsch"
        case .it: return "Italiano"
        }
    }

    /// Flag emoji.
    var flag: String {
        switch self {
        case .ptBR: return "🇧🇷"
        case .es: return "🇪🇸"
        case .fr: return "🇫🇷"
        case .de: return "🇩🇪"
        case .it: return "🇮🇹"
        }
    }

    /// English name for display.
    var englishName: String {
        switch self {
        case .ptBR: return "Portuguese (Brazil)"
        case .es: return "Spanish"
        case .fr: return "French"
        case .de: return "German"
        case .it: return "Italian"
        }
    }
}
