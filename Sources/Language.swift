import Foundation

enum AppLanguage: String {
  case en, tr
  static var current = initialLanguage(UserDefaults.standard.string(forKey: "language"))

  static func initialLanguage(_ saved: String?) -> AppLanguage {
    saved.flatMap(AppLanguage.init(rawValue:)) ?? .en
  }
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
