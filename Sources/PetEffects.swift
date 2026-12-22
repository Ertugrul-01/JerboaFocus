import AppKit

// Draw at the panel's screen scale, anchored around the ears and paws.
enum PetEffects {
  static func draw(_ action: PetAction, at t: Double) {
    func particle(
      _ heart: Bool, _ delay: Double, _ duration: Double, _ x: Double, _ y: Double,
      _ dx: Double, _ dy: Double, _ radius: Double
    ) {
      let u = (t - delay) / duration
      guard u > 0, u < 1 else { return }
      let envelope = min(1, min(u * 5, (1 - u) * 4))
      let arc = sin(u * Double.pi)
      let px = x + dx * u + (heart ? 3 * arc * (dx < 0 ? -1 : 1) : 0)
      let py = y + dy * u + (heart ? 0 : 6 * arc)
      let r = radius * (0.64 + 0.36 * arc) * min(1, 6 * u)
      let shape = NSBezierPath()
      if heart {
        shape.move(to: NSPoint(x: 0, y: -0.92))
        shape.curve(
          to: NSPoint(x: -1, y: 0.34), controlPoint1: NSPoint(x: -0.28, y: -0.68),
          controlPoint2: NSPoint(x: -1, y: -0.26))
        shape.curve(
          to: NSPoint(x: 0, y: 0.60), controlPoint1: NSPoint(x: -1, y: 0.96),
          controlPoint2: NSPoint(x: -0.34, y: 1.12))
        shape.curve(
          to: NSPoint(x: 1, y: 0.34), controlPoint1: NSPoint(x: 0.34, y: 1.12),
          controlPoint2: NSPoint(x: 1, y: 0.96))
        shape.curve(
          to: NSPoint(x: 0, y: -0.92), controlPoint1: NSPoint(x: 1, y: -0.26),
          controlPoint2: NSPoint(x: 0.28, y: -0.68))
      } else {
        for i in 0..<8 {
          let angle = Double(i) * Double.pi / 4 + u * 0.6
          let distance = i % 2 == 0 ? 1.0 : 0.34
          let pt = NSPoint(x: cos(angle) * distance, y: sin(angle) * distance * 1.12)
          if i == 0 { shape.move(to: pt) } else { shape.line(to: pt) }
        }
      }
      shape.close()
      var transform = AffineTransform()
      transform.translate(x: px, y: py)
      transform.scale(r)
      shape.transform(using: transform)
      shape.lineJoinStyle = .round
      shape.lineWidth = 2
      NSColor(srgbRed: 0.38, green: 0.15, blue: 0.065, alpha: 0.82 * envelope).setStroke()
      shape.stroke()
      NSColor(srgbRed: 1, green: heart ? 0.33 : 0.81, blue: heart ? 0.39 : 0.24, alpha: envelope)
        .setFill()
      shape.fill()
      if heart {
        NSColor.white.withAlphaComponent(envelope * 0.93).setFill()
        NSBezierPath(
          ovalIn: NSRect(x: px - 0.68 * r, y: py + 0.22 * r, width: 0.31 * r, height: 0.31 * r)
        ).fill()
      }
    }
    switch action {
    case .cuddle:
      particle(true, 0.21, 1.19, 104, 84, 10, 46, 7)
      particle(true, 0.48, 0.98, 27, 83, -10, 31, 4.5)
    case .encourage:
      particle(false, 0.28, 0.56, 37, 59, -14, 10, 7)
      particle(false, 0.69, 0.63, 38, 60, -15, 21, 6)
      particle(false, 0.82, 0.63, 96, 86, 13, 16, 5)
    case .wave: break
    case .kiss:
      particle(true, 0.52, 1.02, 62, 60, -43, 51, 8)
      particle(true, 0.72, 0.88, 65, 65, 4, 66, 5)
    case .highFive:
      for i in 0..<5 {
        let a = Double(i) * 1.1 + 0.65
        particle(false, 0.68, 0.57, 37, 59, 26 * cos(a), 25 * sin(a), i % 2 == 0 ? 5 : 3)
      }
    case .dance:
      for i in 0..<10 {
        let left = i % 2 == 0
        particle(
          false, 0.12 * Double(i), 0.69, left ? 29 : 104, 62 + Double((i * 17) % 46),
          left ? -12 : 13, 20, Double(4 + i % 4))
      }
    case .hearts:
      for i in 0..<10 {
        let left = i % 2 == 0
        particle(
          true, 0.14 * Double(i), 1.03, left ? 18 : 118, 136 - Double(i % 3) * 6, left ? 6 : -6,
          -87, Double(4 + i % 4))
      }
    }
  }
}
