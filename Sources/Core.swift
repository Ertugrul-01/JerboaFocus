import Foundation

struct Watch: Codable, Identifiable, Equatable {
  var id: String
  var name: String
}
struct Day: Codable, Equatable {
  var time: [String: TimeInterval] = [:]
  var rounds = 0
  var total: Double { time.values.reduce(0, +) }
}
struct Focus: Codable {
  enum Phase: String, Codable { case focus, rest }
  enum Event: Equatable { case goal, rest, ready }
  var minutes = 50, pauseMinutes = 10, goalMinutes = 180
  var courses = ["General"]
  var course = "General"
  var watch = [
    Watch(id: "com.valvesoftware.steam", name: "Steam"),
    Watch(id: "com.hnc.Discord", name: "Discord"),
    Watch(id: "net.whatsapp.WhatsApp", name: "WhatsApp"),
  ]
  var watchEnabled = true, sound = true, showMini = true
  var days: [String: Day] = [:]
  var phase = Phase.focus
  var elapsed: Double = 0
  var since: Date?
  var running: Bool { since != nil }
  var locked: Bool { phase == .rest || running || elapsed > 0 }
  var duration: Double { Double(phase == .focus ? minutes : pauseMinutes) * 60 }
  var remaining: Int { max(0, Int(ceil(duration - elapsed))) }
  var treats: Int { Int(days.values.reduce(0.0) { $0 + $1.total } / 60) }
  var rank: String {
    switch treats {
    case 0..<60: return L("Explorer", "Gezgin")
    case 60..<300: return L("Curious", "Meraklı")
    case 300..<900: return L("Trailblazer", "Araştırmacı")
    default: return L("Focus master", "Odak ustası")
    }
  }
  var nextRank: Int? { [60, 300, 900].first { treats < $0 } }
  static var cal: Calendar {
    var c = Calendar(identifier: .gregorian)
    c.timeZone = .autoupdatingCurrent
    return c
  }
  static func key(_ date: Date) -> String {
    let p = cal.dateComponents([.year, .month, .day], from: date)
    return String(format: "%04d-%02d-%02d", p.year!, p.month!, p.day!)
  }
  static func offset(_ date: Date, _ n: Int) -> Date {
    cal.date(byAdding: .day, value: n, to: date)!
  }
  func day(_ date: Date) -> Day { days[Self.key(date)] ?? Day() }
  func streak(_ now: Date) -> Int {
    var d = day(now).total >= 60 ? now : Self.offset(now, -1)
    var count = 0
    while day(d).total >= 60 {
      count += 1
      d = Self.offset(d, -1)
    }
    return count
  }
  func week(_ now: Date) -> [(Date, Day)] {
    (-6...0).map {
      let d = Self.offset(now, $0)
      return (d, day(d))
    }
  }
  mutating func start(_ now: Date) { if !running { since = now } }
  @discardableResult mutating func advance(_ now: Date) -> [Event] {
    guard var cursor = since, now > cursor else { return [] }
    var events: [Event] = []
    while cursor < now && running {
      let end = cursor.addingTimeInterval(duration - elapsed)
      let sliceEnd = min(end, now)
      if phase == .focus {
        var t = cursor
        while t < sliceEnd {
          let stop = min(Self.cal.dateInterval(of: .day, for: t)!.end, sliceEnd)
          let k = Self.key(t)
          var value = days[k] ?? Day()
          let previous = value.total
          value.time[course, default: 0] += stop.timeIntervalSince(t)
          days[k] = value
          let goal = Double(goalMinutes * 60)
          if previous < goal && value.total >= goal { events.append(.goal) }
          t = stop
        }
      }
      elapsed += sliceEnd.timeIntervalSince(cursor)
      cursor = sliceEnd
      since = cursor
      if cursor >= end {
        elapsed = 0
        if phase == .focus {
          days[Self.key(end.addingTimeInterval(-0.001)), default: Day()].rounds += 1
          phase = .rest
          events.append(.rest)
        } else {
          phase = .focus
          since = nil
          events.append(.ready)
        }
      }
    }
    return events
  }
  mutating func pause(_ now: Date) {
    advance(now)
    since = nil
  }
  mutating func finish(_ now: Date) {
    advance(now)
    elapsed = 0
    since = nil
    phase = .focus
  }
  func distraction(_ front: String?) -> String? {
    guard watchEnabled && running && phase == .focus, let front else { return nil }
    return watch.first(where: { $0.id == front })?.name
  }
  var valid: Bool {
    (1...180).contains(minutes) && (1...60).contains(pauseMinutes)
      && (1...720).contains(goalMinutes) && courses.contains(course) && elapsed >= 0
      && elapsed < duration
  }
}
func clock(_ seconds: Int) -> String { String(format: "%02d:%02d", seconds / 60, seconds % 60) }
func length(_ seconds: Double) -> String {
  let m = Int(seconds / 60)
  if m == 0 {
    return seconds >= 1 ? L("\(Int(seconds)) s", "\(Int(seconds)) sn") : L("0 min", "0 dk")
  }
  return m < 60
    ? L("\(m) min", "\(m) dk")
    : L("\(m/60) hr", "\(m/60) sa") + (m % 60 == 0 ? "" : L(" \(m%60) min", " \(m%60) dk"))
}

enum MinutesField {
  case focus, rest, goal
  var name: String {
    switch self {
    case .focus: return L("Focus", "Odak")
    case .rest: return L("Break", "Mola")
    case .goal: return L("Daily goal", "Günlük hedef")
    }
  }
  var key: WritableKeyPath<Focus, Int> {
    switch self {
    case .focus: return \.minutes
    case .rest: return \.pauseMinutes
    case .goal: return \.goalMinutes
    }
  }
  var limit: Int { self == .focus ? 180 : self == .rest ? 60 : 720 }
  func parse(_ text: String) -> Int? {
    let input = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard input.allSatisfy({ $0.isNumber }), let n = Int(input), (1...limit).contains(n) else {
      return nil
    }
    return n
  }
  func enabled(in state: Focus) -> Bool { self == .goal || !state.locked }
}
