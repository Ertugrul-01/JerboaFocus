import Foundation

struct Walk {
  let origin: CGFloat
  let destination: CGFloat
  let start: TimeInterval
  let duration: TimeInterval
  init(
    from x: CGFloat, toward target: CGFloat, allowed: ClosedRange<CGFloat>, at time: TimeInterval
  ) {
    origin = min(max(x, allowed.lowerBound), allowed.upperBound)
    destination = min(max(target, allowed.lowerBound), allowed.upperBound)
    start = time
    duration = max(0.45, Double(abs(destination - origin)) / 101)
  }
  var row: Int { destination > origin ? 1 : 2 }
  func position(at now: TimeInterval) -> CGFloat {
    let t = min(1, max(0, (now - start) / duration))
    // Short acceleration and deceleration with a steady middle stride.
    let edge = 0.14
    var u = t - 0.5 * edge
    if t < edge { u = t * t / (2 * edge) }
    if t > 1 - edge { u = 1 - edge - (1 - t) * (1 - t) / (2 * edge) }
    return origin + (destination - origin) * min(1, max(0, u / (1 - edge)))
  }
  static func direction(dx: Double, dy: Double) -> Int {
    let sector = Int((atan2(dx, dy) * 8 / Double.pi).rounded())
    return (sector + 16) % 16
  }
}
