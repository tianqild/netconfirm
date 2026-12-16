import Foundation

/// 界面语言。默认跟随系统，可在设置里手动切换（立即生效）
enum AppLanguage: String, CaseIterable, Identifiable {
    case en, zhHans = "zh-Hans", zhHant = "zh-Hant", ja, ko, fr, de, pt = "pt-BR", es

    var id: String { rawValue }

    /// 语言自己的名称（语言选择器里显示）
    var nativeName: String {
        switch self {
        case .en: return "English"
        case .zhHans: return "简体中文"
        case .zhHant: return "繁體中文"
        case .ja: return "日本語"
        case .ko: return "한국어"
        case .fr: return "Français"
        case .de: return "Deutsch"
        case .pt: return "Português (Brasil)"
        case .es: return "Español"
        }
    }

    var locale: Locale { Locale(identifier: rawValue) }

    /// 从系统首选语言里挑第一个支持的
    static func fromSystem(_ preferred: [String] = Locale.preferredLanguages) -> AppLanguage {
        for tag in preferred {
            let t = tag.lowercased()
            if t.hasPrefix("zh") {
                return (t.contains("hant") || t.contains("-tw") || t.contains("-hk") || t.contains("-mo")) ? .zhHant : .zhHans
            }
            if t.hasPrefix("ja") { return .ja }
            if t.hasPrefix("ko") { return .ko }
            if t.hasPrefix("fr") { return .fr }
            if t.hasPrefix("de") { return .de }
            if t.hasPrefix("pt") { return .pt }
            if t.hasPrefix("es") { return .es }
            if t.hasPrefix("en") { return .en }
        }
        return .en
    }
}

enum L10n {
    /// 当前界面语言：设置里选了就用设置，否则跟随系统
    static var current: AppLanguage {
        let saved = UserDefaults.standard.string(forKey: "language") ?? "system"
        return AppLanguage(rawValue: saved) ?? AppLanguage.fromSystem()
    }

    static var locale: Locale { current.locale }

    /// 取文案；缺失时退回英文，再退回 key 本身
    static func string(_ key: String, lang: AppLanguage? = nil) -> String {
        let l = lang ?? current
        guard let row = Strings.table[key] else { return key }
        let i = AppLanguage.allCases.firstIndex(of: l) ?? 0
        return i < row.count ? row[i] : row[0]
    }

    /// 自检：每条文案 9 种语言齐全，且占位符一致
    static func selfTest() -> Bool {
        var ok = true
        let n = AppLanguage.allCases.count
        let placeholder = try! NSRegularExpression(pattern: "%(\\d+\\$)?@")
        func count(_ s: String) -> Int { placeholder.numberOfMatches(in: s, range: NSRange(s.startIndex..., in: s)) }
        for (key, row) in Strings.table {
            if row.count != n { print("l10n: \(key) has \(row.count) translations, expected \(n)"); ok = false; continue }
            let expected = count(row[0])
            for (i, s) in row.enumerated() where count(s) != expected || s.isEmpty {
                print("l10n: \(key) [\(AppLanguage.allCases[i].rawValue)] placeholder mismatch or empty")
                ok = false
            }
        }
        return ok
    }
}

/// 取当前语言的文案，可带 %@ / %1$@ 占位符
func L(_ key: String, _ args: String...) -> String {
    let template = L10n.string(key)
    return args.isEmpty ? template : String(format: template, locale: L10n.locale, arguments: args)
}

/// 时长：秒或分钟（重试间隔、检测间隔）
func durationText(seconds: Int) -> String {
    seconds < 60 ? L("unit.seconds", String(seconds)) : L("unit.minutes", String(seconds / 60))
}
