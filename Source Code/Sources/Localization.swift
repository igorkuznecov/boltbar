import Foundation

/// Языки, при которых меню на русском: СНГ, а также Украина, Эстония и Латвия (коды ISO 639-1)
private let russianMenuLanguages: Set<String> = [
    "ru", "be", "uk",               // Россия, Беларусь, Украина
    "kk", "ky", "uz", "tg", "tk",   // Казахстан, Киргизия, Узбекистан, Таджикистан, Туркмения
    "hy", "az", "ka",               // Армения, Азербайджан, Грузия
    "et", "lv",                     // Эстония, Латвия
]

/// Нужен ли русский для языка вида "kk-KZ"; для всех остальных языков меню на английском
func usesRussian(_ languageIdentifier: String) -> Bool {
    let locale = Locale(identifier: languageIdentifier)
    guard let code = locale.language.languageCode?.identifier else { return false }
    // Молдавский — это румынский, поэтому румынский считается, только если регион — Молдова
    if code == "ro" { return (locale.region ?? Locale.current.region)?.identifier == "MD" }
    return russianMenuLanguages.contains(code)
}

/// Русские строки, если первый язык системы (или язык, выбранный для Bolt
/// в Настройках → Язык и регион → Приложения) из списка выше; иначе nil — английский
private let russianStrings: Bundle? = usesRussian(Locale.preferredLanguages.first ?? "en")
    ? Bundle.main.path(forResource: "ru", ofType: "lproj").flatMap(Bundle.init(path:))
    : nil

/// Строка интерфейса: английский текст служит ключом, перевод — в ru.lproj/Localizable.strings
func localized(_ english: String) -> String {
    russianStrings?.localizedString(forKey: english, value: english, table: nil) ?? english
}
