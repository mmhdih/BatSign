import SwiftUI

enum EzcallLanguage: String, CaseIterable {
    case en, fa

    static let preference = "ezcall.language"

    static var current: Self {
        UserDefaults.standard.string(forKey: preference).flatMap(Self.init(rawValue:)) ?? system
    }

    /// The iPhone's language for this app (Settings → Apps → Language), used until one is chosen here.
    static var system: Self {
        for identifier in Bundle.main.preferredLocalizations + Locale.preferredLanguages {
            let code = identifier.lowercased()
            if code.hasPrefix("fa") { return .fa }
            if code.hasPrefix("en") { return .en }
        }
        return .en
    }

    var name: String {
        switch self {
        case .en: "English"
        case .fa: "فارسی"
        }
    }

    var locale: Locale { Locale(identifier: rawValue) }

    var direction: LayoutDirection { self == .fa ? .rightToLeft : .leftToRight }

    var bundle: Bundle? {
        Bundle.main.url(forResource: rawValue, withExtension: "lproj").flatMap { Bundle(url: $0) }
    }
}

func ezText(_ rawKey: String, _ arguments: CVarArg...) -> String {
    guard !rawKey.isEmpty else { return "" }
    let key = legacyBrandText(rawKey)
    let language = EzcallLanguage.current
    let format = language.bundle?.localizedString(forKey: key, value: key, table: nil) ?? key
    return arguments.isEmpty ? format : String(format: format, locale: language.locale, arguments: arguments)
}

/// Older Android Senders name the app "ezcall" or "EasyCall" in the messages they send, or "بت ساین"
/// in Persian; match them to the Bat Sign text. The product name is always written "Bat Sign".
func legacyBrandText(_ text: String) -> String {
    var text = text
    if text.contains("بت") {
        text = text.replacingOccurrences(of: "بت[ \u{200C}]?ساین", with: "Bat Sign", options: .regularExpression)
    }
    guard text.contains(" "), text.range(of: "call", options: .caseInsensitive) != nil else { return text }
    return text.replacingOccurrences(of: #"(?<![\w./:@-])(EasyCall|EZcall|ezcall)(?![\w:/@_-]|\.[A-Za-z])"#,
                                     with: "Bat Sign", options: .regularExpression)
}

enum EzcallAppearance: String, CaseIterable {
    case system = "System", light = "Light", dark = "Dark"

    static let preference = "BatSignAppearance"
    private static let legacyPreference = "ezcall.appearance"

    /// Keeps the appearance chosen before the Personalization settings.
    static func migrateLegacyPreference(_ defaults: UserDefaults = .standard) {
        guard defaults.object(forKey: preference) == nil, let domain = Bundle.main.bundleIdentifier,
              let legacy = defaults.persistentDomain(forName: domain)?[legacyPreference] as? String,
              Self(rawValue: legacy) != nil else { return }
        defaults.set(legacy, forKey: preference)
        defaults.removeObject(forKey: legacyPreference)
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

struct EzcallAppearancePicker: View {
    @AppStorage(EzcallAppearance.preference) private var appearance = EzcallAppearance.system

    var body: some View {
        Picker(selection: $appearance) {
            ForEach(EzcallAppearance.allCases, id: \.self) { choice in
                Text(LocalizedStringKey(choice.rawValue)).tag(choice)
            }
        } label: {
            Label("Appearance", systemImage: "circle.lefthalf.filled")
        }
    }
}

struct EzcallLanguagePicker: View {
    @AppStorage(EzcallLanguage.preference) private var language = EzcallLanguage.system

    var body: some View {
        Picker(selection: $language) {
            ForEach(EzcallLanguage.allCases, id: \.self) { choice in
                Text(verbatim: choice.name).tag(choice)
            }
        } label: {
            Label("Language", systemImage: "globe")
        }
    }
}
