import Foundation

// All progress comes from the existing focus ledger, including partial sessions.
struct Friendship {
  static var tiers: [(minutes: Int, name: String)] {
    [
      (0, L("Just met", "Tanışma")), (25, L("Friends", "Arkadaş")),
      (90, L("Close friends", "Dost")), (300, L("Companions", "Yol arkadaşı")),
      (900, L("Best friends", "Can dostu")),
    ]
  }
  let minutes: Int
  let index: Int
  init(_ minutes: Int) {
    self.minutes = max(0, minutes)
    index = Self.tiers.lastIndex { $0.minutes <= minutes } ?? 0
  }
  var level: Int { index + 1 }
  var name: String { Self.tiers[index].name }
  var next: (minutes: Int, name: String)? { level < Self.tiers.count ? Self.tiers[level] : nil }
  var progress: Double {
    guard let target = next else { return 1 }
    let base = Self.tiers[index].minutes
    return Double(minutes - base) / Double(target.minutes - base)
  }
  var actions: [PetAction] { PetAction.allCases.filter { $0.unlock <= level } }
}
extension Focus {
  var bond: Friendship { Friendship(treats) }
  var levelAtStart: Int {
    let total = days.values.reduce(0.0) { $0 + $1.total }
    return Friendship(Int(max(0, total - (phase == .focus ? elapsed : 0)) / 60)).level
  }
}

enum PetAction: CaseIterable {
  case cuddle, encourage, wave, kiss, highFive, dance, hearts
  var title: String {
    switch self {
    case .cuddle: return L("Pet", "Sev")
    case .encourage: return L("Cheer me on", "Cesaret ver")
    case .wave: return L("Wave", "Selam ver")
    case .kiss: return L("Blow a kiss", "Öpücük")
    case .highFive: return L("High five", "Çak bir pati")
    case .dance: return L("Star dance", "Yıldız dansı")
    case .hearts: return L("Heart shower", "Kalp yağmuru")
    }
  }
  var unlock: Int {
    switch self {
    case .cuddle, .wave, .encourage: return 1
    case .kiss: return 2
    case .highFive: return 3
    case .dance: return 4
    case .hearts: return 5
    }
  }
  var icon: String {
    switch self {
    case .cuddle: return "heart.fill"
    case .wave: return "hand.wave.fill"
    case .encourage: return "bolt.fill"
    case .kiss: return "heart.circle.fill"
    case .highFive: return "pawprint.fill"
    case .dance: return "sparkles"
    case .hearts: return "heart.circle"
    }
  }
  // Each entry is an atlas cell held until its end time in centiseconds.
  var sequence: [(Int, Int)] {
    switch self {
    case .cuddle:
      return [(9, 64), (21, 65), (39, 66), (50, 67), (109, 68), (125, 3), (138, 2), (151, 0)]
    case .encourage:
      return [
        (11, 56), (23, 57), (36, 58), (47, 59), (60, 60), (73, 61), (87, 60), (105, 61), (119, 57),
        (139, 3), (153, 0),
      ]
    case .wave: return [(12, 24), (25, 25), (40, 26), (52, 27), (69, 26), (82, 25), (97, 24)]
    case .kiss:
      return [
        (12, 48), (24, 49), (44, 50), (66, 51), (78, 52), (91, 53), (135, 3), (150, 2), (166, 0),
      ]
    case .highFive:
      return [
        (14, 32), (23, 33), (38, 34), (47, 35), (57, 36), (70, 25), (96, 26), (112, 27), (132, 3),
        (150, 0),
      ]
    case .dance:
      return [
        (12, 25), (25, 26), (38, 27), (47, 32), (58, 33), (71, 34), (81, 35), (90, 36), (102, 50),
        (115, 51), (128, 52), (141, 51), (154, 53), (176, 68), (191, 0),
      ]
    case .hearts:
      return [
        (11, 48), (25, 49), (37, 50), (63, 51), (74, 52), (84, 53), (93, 32), (103, 33), (119, 34),
        (130, 35), (140, 36), (154, 65), (166, 66), (181, 67), (216, 68), (232, 0),
      ]
    }
  }
  var duration: Double { Double(sequence.last!.0) / 100 }
  func cell(_ seconds: Double) -> Int {
    sequence.first { Double($0.0) > seconds * 100 }?.1 ?? 0
  }
}
