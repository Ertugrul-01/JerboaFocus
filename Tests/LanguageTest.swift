import Foundation

@main struct LanguageTest {
  static func main() throws {
    assert(AppLanguage.initialLanguage(nil) == .en)
    assert(AppLanguage.initialLanguage("unknown") == .en)
    assert(AppLanguage.initialLanguage("en") == .en)
    assert(AppLanguage.initialLanguage("tr") == .tr)
    AppLanguage.current = AppLanguage.initialLanguage(nil)
    var s = Focus()
    assert(s.courses == ["General"] && s.days.isEmpty)
    assert(treatCount(1) == "1 treat" && treatCount(0) == "0 treats")
    assert(dayCount(1) == "1 day" && sessionCount(2) == "2 sessions")
    assert(length(3900) == "1 hr 5 min" && MinutesField.focus.name == "Focus")
    assert(Friendship(25).name == "Friends" && PetAction.kiss.title == "Blow a kiss")
    s.courses.append("Türkçe")
    s.days["2026-05-10"] = Day(time: ["General": 1560, "Türkçe": 30])
    let data = try JSONEncoder().encode(s)
    AppLanguage.current = .tr
    let t = try JSONDecoder().decode(Focus.self, from: data)
    assert(t.days == s.days && t.treats == 26 && t.bond.name == "Arkadaş")
    assert(subjectTitle(t.course) == "Genel" && subjectTitle("Türkçe") == "Türkçe")
    assert(treatCount(4) == "4 yem" && PetAction.kiss.title == "Öpücük")
    assert(length(3900) == "1 sa 5 dk" && MinutesField.goal.name == "Günlük hedef")
    print("PASS English default, saved language, live language changes, plural forms, subject history, rewards")
  }
}
