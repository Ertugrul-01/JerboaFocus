import AppKit
import SwiftUI

enum DesktopArt {
  static func cut(_ file: String, _ w: Int, _ h: Int, _ n: Int, _ count: Int) -> [NSImage] {
    let url = Art.base.appendingPathComponent(file)
    let img = NSImage(contentsOf: url)!.cgImage(forProposedRect: nil, context: nil, hints: nil)!
    return (0..<count).map { j in
      let crop = img.cropping(to: CGRect(x: j % n * w, y: j / n * h, width: w, height: h))!
      return NSImage(cgImage: crop, size: NSSize(width: w, height: h))
    }
  }
  static let original = cut("pet.png", 192, 208, 8, 88)
  static let paper = cut("scroll.png", 543, 724, 4, 4)
}

// The panel never becomes the active app while the pet walks or is dragged.
final class DesktopPet: NSView {
  static let size = NSSize(width: 136, height: 148)
  let model: Model
  var walk: Walk?
  var nextMove = 0.0
  var reaction: PetAction?
  var started = 0.0, effectTime = 0.0
  var seenCheer = 0
  func play(_ action: PetAction) {
    guard window?.isVisible == true else { return }
    idle()
    seenCheer = model.cheerToken
    reaction = action
    started = clockNow
    step()
  }
  var previousFrame = ""
  var previousMode = ""
  var epoch = 0.0
  var frameNumber = 0, paperPose: Int?
  var note = "", digits = ""
  var pressed: NSPoint?, startPoint = NSPoint.zero
  var moved = false, menuOpen = false
  var pulse: Timer?
  var clockNow: Double { ProcessInfo.processInfo.systemUptime }
  var reduced: Bool { NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }
  var roam: Bool { model.roam }
  var boundsOnScreen: NSRect {
    window?.screen?.visibleFrame ?? NSScreen.main?.visibleFrame ?? .zero
  }
  init(_ m: Model) {
    model = m
    super.init(frame: NSRect(origin: .zero, size: Self.size))
    setAccessibilityElement(true)
    setAccessibilityRole(.button)
    refreshLabels()
  }
  func refreshLabels() {
    setAccessibilityLabel(L("Jerboa • Focus menu", "Jerboa • Çalışma menüsü"))
    toolTip = L("Click for the menu · Drag to move", "Menü için tıkla · Taşımak için sürükle")
  }
  required init?(coder: NSCoder) { fatalError() }
  override var isOpaque: Bool { false }
  override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
  override func accessibilityPerformPress() -> Bool {
    showMenu()
    return true
  }
  func start() {
    guard pulse == nil else { return }
    nextMove = clockNow + 2.3
    pulseAt(0.10)
    step()
  }
  func pulseAt(_ seconds: Double) {
    if let pulse, abs(pulse.timeInterval - seconds) < 0.001 { return }
    pulse?.invalidate()
    let t = Timer(timeInterval: seconds, repeats: true) { [weak self] _ in self?.step() }
    t.tolerance = seconds * 0.14
    RunLoop.main.add(t, forMode: .common)
    pulse = t
  }
  func stop() {
    pulse?.invalidate()
    pulse = nil
    walk = nil
    pressed = nil
    reaction = nil
  }
  func confine() {
    guard let w = window else { return }
    let zone = boundsOnScreen
    guard zone.width >= bounds.width, zone.height >= bounds.height else { return }
    let p = w.frame.origin
    let x = min(max(p.x, zone.minX), zone.maxX - bounds.width)
    let y = min(max(p.y, zone.minY), zone.maxY - bounds.height)
    w.setFrameOrigin(NSPoint(x: x, y: y))
    walk = nil
  }
  func idle(_ delay: Double = 12) {
    walk = nil
    nextMove = clockNow + delay
  }
  func plan(_ t: Double) {
    guard let w = window else { return }
    let z = boundsOnScreen
    let a = z.minX + 6
    let b = z.maxX - bounds.width - 6
    guard b - a > 100 else { return }
    let x = w.frame.minX
    var sign: CGFloat = Bool.random() ? 1 : -1
    if x - a < 140 { sign = 1 }
    if b - x < 140 { sign = -1 }
    let distance = CGFloat.random(in: 145...min(355, max(150, z.width * 0.32)))
    walk = Walk(from: x, toward: x + sign * distance, allowed: a...b, at: t)
  }
  func step() {
    guard let w = window, w.isVisible else { return }
    let t = clockNow
    let cursor = NSEvent.mouseLocation
    let near = w.frame.insetBy(dx: -12, dy: -10).contains(cursor)
    let resting = model.state.phase == .rest
    if let action = reaction, t - started >= action.duration || (model.state.locked && !resting) {
      reaction = nil
    }
    let cheering =
      model.cheer != nil && model.cheerToken != seenCheer && (!model.state.locked || resting)
    let timed = model.state.locked
    let motionOff = reduced
    let canWalk =
      roam && !timed && !cheering && !motionOff && !menuOpen && pressed == nil && !near
      && reaction == nil
    if !canWalk {
      if walk != nil { idle(4) }
      if near { nextMove = max(nextMove, t + 2) }
    } else if walk == nil && t >= nextMove {
      plan(t)
    }
    if let trip = walk {
      let x = trip.position(at: t)
      w.setFrameOrigin(NSPoint(x: x.rounded(), y: w.frame.minY))
      if t >= trip.start + trip.duration { idle(Double.random(in: 8...20)) }
    }
    pulseAt((walk != nil || reaction != nil) && !motionOff ? 1 / 30 : (motionOff ? 0.25 : 0.09))
    let current =
      reaction != nil
      ? "reaction" : cheering ? "jump" : timed ? "paper" : walk != nil ? "walk" : "idle"
    if current != previousMode {
      epoch = t
      previousMode = current
    }
    let dt = t - epoch
    var pose: Int?
    var caption = ""
    var time = ""
    var cell = 0
    switch current {
    case "reaction":
      if let action = reaction {
        effectTime = motionOff ? action.duration * 0.55 : t - started
        cell = action.cell(effectTime)
        caption = action.title
      }
    case "jump":
      let jump = [0, 1, 2, 3, 4, 0]
      cell = motionOff ? 0 : 32 + jump[min(jump.count - 1, Int(dt / 0.145))]
      if dt > 0.85 { seenCheer = model.cheerToken }
    case "walk":
      if let trip = walk { cell = trip.row * 8 + Int(dt / 0.124) % 8 }
    case "paper":
      let blink = !motionOff && dt.truncatingRemainder(dividingBy: 4.1) > 3.88
      pose = resting ? 3 : model.appName != nil ? 2 : blink ? 1 : 0
      caption =
        !model.state.running
        ? L("PAUSED", "DURDU")
        : resting
          ? L("BREAK", "MOLA")
          : model.appName != nil ? L("REFOCUS", "ODAĞA DÖN") : L("FOCUS", "ODAK")
      time = clock(model.state.remaining)
    default:
      let dx = cursor.x - w.frame.midX
      let dy = cursor.y - w.frame.midY
      if !motionOff && hypot(dx, dy) > 38 && hypot(dx, dy) < 250 {
        cell = 72 + Walk.direction(dx: dx, dy: dy)
      } else if !motionOff {
        cell = Mood.idle.order[Int(dt / 0.155) % Mood.idle.order.count]
      }
    }
    let token = "\(cell)-\(pose ?? -1)-\(caption)-\(time)"
    if token != previousFrame || (reaction != nil && !motionOff) {
      previousFrame = token
      frameNumber = cell
      paperPose = pose
      note = caption
      digits = time
      if accessibilityValue() as? String != caption + " " + time {
        setAccessibilityValue(caption + " " + time)
      }
      needsDisplay = true
    }

  }
  override func draw(_ dirtyRect: NSRect) {
    NSGraphicsContext.current?.imageInterpolation = .high
    NSColor.clear.setFill()
    bounds.fill(using: .copy)
    if let pose = paperPose {
      let width = bounds.height * 543 / 724
      let rect = NSRect(x: (bounds.width - width) / 2, y: 0, width: width, height: bounds.height)
      DesktopArt.paper[pose].draw(in: rect, from: .zero, operation: .sourceOver, fraction: 1)
      let cx = rect.midX - 0.5
      let col = NSColor(srgbRed: 0.24, green: 0.115, blue: 0.055, alpha: 1)
      func centered(_ text: String, _ font: NSFont, _ y: CGFloat, _ color: NSColor) {
        let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
        let size = (text as NSString).size(withAttributes: attrs)
        (text as NSString).draw(
          at: NSPoint(x: cx - size.width / 2, y: y - size.height / 2), withAttributes: attrs)
      }
      centered(
        note, .systemFont(ofSize: 6.7, weight: .bold), 48.5,
        NSColor(srgbRed: 0.56, green: 0.23, blue: 0.08, alpha: 1))
      centered(
        digits, .monospacedDigitSystemFont(ofSize: digits.count > 5 ? 15 : 17, weight: .bold), 36.5,
        col)
    } else {
      DesktopArt.original[frameNumber].draw(
        in: bounds, from: .zero, operation: .sourceOver, fraction: 1)
      if let action = reaction { PetEffects.draw(action, at: effectTime) }
    }
  }
  override func mouseDown(with event: NSEvent) {
    pressed = NSEvent.mouseLocation
    startPoint = window?.frame.origin ?? .zero
    moved = false
    idle()
  }
  override func mouseDragged(with event: NSEvent) {
    guard let p = pressed else { return }
    let loc = NSEvent.mouseLocation
    let dx = loc.x - p.x
    let dy = loc.y - p.y
    guard moved || hypot(dx, dy) > 3 else { return }
    moved = true
    window?.setFrameOrigin(NSPoint(x: startPoint.x + dx, y: startPoint.y + dy))
  }
  override func mouseUp(with event: NSEvent) {
    pressed = nil
    idle(10)
    if moved {
      confine()
      if let point = window?.frame.origin {
        UserDefaults.standard.set(NSStringFromPoint(point), forKey: "petPoint")
      }
    } else {
      showMenu()
    }
  }
  override func rightMouseDown(with event: NSEvent) { showMenu() }
  func showMenu() {
    guard !menuOpen else { return }
    menuOpen = true
    idle()
    let menu = NSMenu()
    func add(_ title: String, _ action: Selector?) {
      let item = menu.addItem(withTitle: title, action: action, keyEquivalent: "")
      item.target = self
    }
    let course = model.state.phase == .rest ? L("Break", "Mola") : subjectTitle(model.state.course)
    add("\(course) · \(clock(model.state.remaining))", nil)
    add(model.action, #selector(toggle))
    if model.state.locked {
      add(
        model.state.phase == .rest ? L("Skip break", "Molayı geç") : L("End session", "Turu bitir"),
        #selector(finish))
    }
    menu.addItem(.separator())
    add(L("Open Jerboa Focus", "Focus’u aç"), #selector(openFocus))
    add(
      roam ? L("Stay here", "Yerinde kal") : L("Roam when idle", "Ekranda gezin"),
      #selector(changeRoam))
    menu.addItem(.separator())
    let bond = model.state.bond
    add("♥  " + bond.name + L(" · Level ", " · Seviye ") + String(bond.level), nil)
    if !model.state.locked {
      for action in bond.actions { add(action.title, #selector(interact(_:))) }
    }
    menu.addItem(.separator())
    add(L("Hide Jerboa", "Jerboa’yı gizle"), #selector(hidePet))
    menu.popUp(positioning: nil, at: NSPoint(x: bounds.midX, y: bounds.height * 0.55), in: self)
    menuOpen = false
    if reaction == nil { idle(3) }
  }
  @objc func toggle() {
    model.toggle()
    step()
  }
  @objc func finish() {
    model.finish()
    step()
  }
  @objc func changeRoam() {
    model.roam.toggle()
    idle(1)
  }
  @objc func hidePet() { model.mini?(false) }
  @objc func interact(_ item: NSMenuItem) {
    if let action = PetAction.allCases.first(where: { $0.title == item.title }) {
      model.request(action)
    }
  }
  @objc func openFocus() { model.display?() }
}
