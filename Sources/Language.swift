import Foundation

enum AppLanguage: String {
  case en, tr
  static var current: AppLanguage = {
    if let saved = UserDefaults.standard.string(forKey: "language"),
      let choice = AppLanguage(rawValue: saved)
    {
      return choice
    }
    return Locale.preferredLanguages.first?.hasPrefix("tr") == true ? .tr : .en
  }()
}

func L(_ english: String, _ turkish: String) -> String {
  AppLanguage.current == .tr ? turkish : english
}
func subjectTitle(_ subject: String) -> String {
  subject == "General" ? L("General", "Genel") : subject
}
func treatCount(_ n: Int) -> String {
  L(n == 1 ? "1 treat" : "\(n) treats", "\(n) yem")
}
func dayCount(_ n: Int) -> String {
  L(n == 1 ? "1 day" : "\(n) days", "\(n) gün")
}
func sessionCount(_ n: Int) -> String {
  L(n == 1 ? "1 session" : "\(n) sessions", "\(n) tam tur")
}
