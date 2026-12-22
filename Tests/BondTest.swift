import Foundation

@main struct BondTest {
  static func main() throws {
    for (i, tier) in Friendship.tiers.enumerated() {
      let b = Friendship(tier.minutes)
      assert(b.level == i + 1 && b.name == tier.name)
      if i > 0 { assert(Friendship(tier.minutes - 1).level == i) }
      assert(b.progress == (b.next == nil ? 1 : 0))
      assert(b.actions.count == i + 3)
    }
    assert(Friendship(99999).progress == 1 && Friendship(99999).next == nil)
    for action in PetAction.allCases {
      let valid = Set(
        Array(0...5) + Array(24...27) + Array(32...36) + Array(48...53) + Array(56...61)
          + Array(64...69))
      var prev = 0
      for (end, cell) in action.sequence {
        assert(end > prev && valid.contains(cell))
        assert(action.cell(Double(end - 1) / 100) == cell)
        prev = end
      }
      assert(action.cell(action.duration + 0.1) == 0)
    }
    let t = Date()
    var s = Focus()
    s.days["2026-01-01"] = Day(time: ["A": 1440])
    s.minutes = 1
    s.start(t)
    s.pause(t.addingTimeInterval(30))
    assert(s.bond.level == 1)
    s.start(t.addingTimeInterval(240))
    s.advance(t.addingTimeInterval(269))
    assert(s.levelAtStart == 1 && s.bond.level == 1)
    s.advance(t.addingTimeInterval(270))
    assert(s.bond.level == 2 && s.phase == .rest)
    s.advance(t.addingTimeInterval(880))
    assert(s.bond.minutes == 25 && !s.running)
    s = try JSONDecoder().decode(Focus.self, from: JSONEncoder().encode(s))
    assert(s.bond.actions.contains(.kiss))
    print(
      "PASS all friendship tiers, animation sequences, prior records, pause, rest and persistence")
  }
}
