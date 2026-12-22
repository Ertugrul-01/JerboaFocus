import Foundation

@main struct Tests {
  static func main() {
    for start in stride(from: -1750, through: -180, by: 90) {
      for dest in [-2300, -1038, -682, 400] {
        let trip = Walk(from: CGFloat(start), toward: CGFloat(dest), allowed: -1800...(-175), at: 5)
        assert(trip.position(at: 0) == CGFloat(start))
        var prev = trip.origin
        for i in 1...100 {
          let point = trip.position(at: 5 + trip.duration * Double(i) / 100)
          assert(point >= -1800 && point <= -175)
          assert(trip.row == 1 ? point >= prev : point <= prev)
          prev = point
        }
        assert(abs(prev - trip.destination) < 0.01)
      }
    }
    for i in 0..<16 {
      let angle = Double(i) * Double.pi / 8
      assert(Walk.direction(dx: sin(angle), dy: cos(angle)) == i)
    }
    print("PASS left and right walks, screen edges and 16 gaze directions")
  }
}
