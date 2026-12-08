import Foundation

enum AppLang: String, CaseIterable, Identifiable {
    case az, en
    var id: String { rawValue }
    var label: String { self == .az ? "Azərbaycanca" : "English" }
}

/// App language, stored in UserDefaults under the same key the Settings screen binds to.
enum Lang {
    static let storageKey = "lang"
    static var current: AppLang {
        get { AppLang(rawValue: UserDefaults.standard.string(forKey: storageKey) ?? "") ?? .az }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: storageKey) }
    }
}

/// Translates a UI string (English is the key). Falls back to the key itself.
func tr(_ s: String) -> String { Lang.current == .az ? (UIStrings.az[s] ?? s) : s }

/// Translates a format string, then fills in the arguments (use %1$@ in translations to reorder).
func trf(_ s: String, _ args: CVarArg...) -> String { String(format: tr(s), arguments: args) }
