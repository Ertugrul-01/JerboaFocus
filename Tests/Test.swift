import Foundation

@main struct Tests {
  static func main() throws {
    for f in [MinutesField.focus, .rest, .goal] {
      assert(f.parse(" 01 ") == 1 && f.parse(String(f.limit)) == f.limit)
      for bad in ["", "0", "-1", "2.5", "2a", String(f.limit + 1)] { assert(f.parse(bad) == nil) }
      var t = Focus()
      assert(f.enabled(in: t))
      t.start(Date())
      assert(f.enabled(in: t) == (f == .goal))
    }
    let d = Focus.cal.startOfDay(for: Date()).addingTimeInterval(3600)
    var s = Focus()
    assert(s.remaining == 3000 && s.valid && s.streak(d) == 0)
    s.start(d)
    s.start(d.addingTimeInterval(10))
    assert(s.distraction("com.hnc.Discord") == "Discord")
    s.pause(d.addingTimeInterval(75))
    assert(s.remaining == 2925 && s.distraction("com.hnc.Discord") == nil)
    assert(s.treats == 1 && s.day(d).total == 75)
    s = try JSONDecoder().decode(Focus.self, from: JSONEncoder().encode(s))
    s.start(d.addingTimeInterval(100))
    let e = s.advance(d.addingTimeInterval(3025))
    assert(e == [.rest] && s.phase == .rest && s.remaining == 600 && s.day(d).rounds == 1)
    assert(s.distraction("com.hnc.Discord") == nil)
    let end = s.advance(d.addingTimeInterval(6000))
    assert(end == [.ready] && !s.running && s.remaining == 3000 && s.treats == 50)
    s.course = "Genel"
    s.minutes = 2
    s.goalMinutes = 51
    s.start(d.addingTimeInterval(6100))
    let g = s.advance(d.addingTimeInterval(6160))
    assert(g == [.goal])
    s.finish(d.addingTimeInterval(6190))
    assert(s.day(d).time["Genel"] == 90 && !s.locked && s.treats == 51)
    assert(s.streak(Focus.offset(d, 1)) == 1 && s.streak(Focus.offset(d, 2)) == 0)
    let midnight = Focus.cal.startOfDay(for: Focus.offset(d, 1))
    s.start(midnight.addingTimeInterval(-60))
    let midnightEvents = s.advance(midnight.addingTimeInterval(2000))
    assert(
      midnightEvents == [.rest, .ready] && s.day(midnight).total == 60 && s.day(d).total == 3150)
    assert(s.streak(midnight) == 2 && s.week(midnight).count == 7 && s.day(midnight).rounds == 1)
    assert(s.week(Focus.offset(d, 7)).map { $0.1.total }.reduce(0, +) == 60)
    var a = Focus()
    a.start(d)
    for i in 1...30000 { a.advance(d.addingTimeInterval(Double(i) / 10)) }
    assert(a.treats == 50 && a.day(d).rounds == 1 && a.phase == .rest)
    print(
      "PASS timer, pause, resume, persistence, rewards, break, app reaction, goal, partial study, midnight, streak, seven-day window, repeated ticks"
    )
  }
}
