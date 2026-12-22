import AppKit
import SwiftUI

final class PetPanel: NSPanel {
  override var canBecomeKey: Bool { false }
  override var canBecomeMain: Bool { false }
}
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
  let m = Model()
  var window: NSWindow!
  var panel: PetPanel!
  var pet: DesktopPet!
  var status: NSStatusItem!
  var timer: Timer?

  func applicationDidFinishLaunching(_ note: Notification) {
    NSApp.appearance = NSAppearance(named: .aqua)
    menu()
    window = NSWindow(
      contentRect: NSRect(x: 0, y: 0, width: 850, height: 574),
      styleMask: [.titled, .closable, .miniaturizable, .fullSizeContentView], backing: .buffered,
      defer: false)
    window.title = "Jerboa Focus"
    window.titleVisibility = .hidden
    window.titlebarAppearsTransparent = true
    window.isReleasedWhenClosed = false
    window.isMovableByWindowBackground = true
    window.standardWindowButton(.zoomButton)?.isHidden = true
    window.backgroundColor = NSColor(paper)
    window.delegate = self
    let host = NSHostingView(rootView: Root(m: m))
    host.safeAreaRegions = []
    window.contentView = host
    window.setContentSize(NSSize(width: 850, height: 574))
    window.center()
    panel = PetPanel(
      contentRect: NSRect(origin: .zero, size: DesktopPet.size),
      styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
    panel.isFloatingPanel = true
    panel.level = .floating
    panel.hidesOnDeactivate = false
    panel.isMovableByWindowBackground = false
    panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
    panel.isOpaque = false
    panel.backgroundColor = .clear
    panel.hasShadow = false
    pet = DesktopPet(m)
    panel.contentView = pet
    m.animate = { [weak self] action in self?.pet.play(action) }
    panel.isReleasedWhenClosed = false
    if let visible = NSScreen.main?.visibleFrame {
      panel.setFrameOrigin(NSPoint(x: visible.maxX - 167, y: visible.minY + 16))
    }
    if let value = UserDefaults.standard.string(forKey: "petPoint") {
      panel.setFrameOrigin(NSPointFromString(value))
    }
    NotificationCenter.default.addObserver(
      self, selector: #selector(alignPet),
      name: NSApplication.didChangeScreenParametersNotification, object: nil)
    panel.title = L("Jerboa · Desktop", "Jerboa · Masaüstü")
    m.display = { [weak self] in self?.show() }
    m.mini = { [weak self] v in self?.mini(v) }
    m.updateMenu = { [weak self] in self?.update() }
    status = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    status.button?.target = self
    status.button?.action = #selector(show)
    status.button?.font = NSFont.monospacedDigitSystemFont(ofSize: 13, weight: .medium)
    status.button?.imagePosition = .imageLeading
    let center = NSWorkspace.shared.notificationCenter
    center.addObserver(
      self, selector: #selector(front(_:)), name: NSWorkspace.didActivateApplicationNotification,
      object: nil)
    center.addObserver(
      self, selector: #selector(sleepNow), name: NSWorkspace.willSleepNotification, object: nil)
    center.addObserver(
      self, selector: #selector(wake), name: NSWorkspace.didWakeNotification, object: nil)
    m.languageChanged = { [weak self] in
      guard let self else { return }
      self.menu()
      self.panel.title = L("Jerboa · Desktop", "Jerboa · Masaüstü")
      self.pet.refreshLabels()
      self.pet.step()
      self.update()
    }
    m.load()
    if UserDefaults.standard.object(forKey: "showPet") as? Bool ?? true { mini(true) }
    update()
    show()
    let t = Timer(timeInterval: 0.5, repeats: true) { [weak self] _ in self?.m.tick() }
    t.tolerance = 0.08
    RunLoop.main.add(t, forMode: .common)
    timer = t
  }
  func menu() {
    let bar = NSMenu()
    let entry = NSMenuItem()
    bar.addItem(entry)
    let a = NSMenu()
    a.addItem(
      withTitle: L("Show Jerboa Focus", "Jerboa Focus’u göster"), action: #selector(show),
      keyEquivalent: "0"
    ).target = self
    a.addItem(
      withTitle: L("Show or Hide Jerboa", "Jerboa’yı göster / gizle"),
      action: #selector(toggleMini), keyEquivalent: "m"
    ).target = self
    a.addItem(
      withTitle: L("Settings…", "Ayarlar…"), action: #selector(settings), keyEquivalent: ","
    ).target = self
    a.addItem(.separator())
    a.addItem(
      withTitle: L("Hide Jerboa Focus", "Jerboa Focus’u gizle"),
      action: #selector(NSApplication.hide(_:)), keyEquivalent: "h")
    a.addItem(
      withTitle: L("Quit Jerboa Focus", "Jerboa Focus’tan çık"),
      action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
    entry.submenu = a
    let edit = NSMenuItem()
    bar.addItem(edit)
    let ed = NSMenu(title: L("Edit", "Düzen"))
    for (name, action, key) in [
      (L("Undo", "Geri al"), "undo:", "z"), (L("Cut", "Kes"), "cut:", "x"),
      (L("Copy", "Kopyala"), "copy:", "c"), (L("Paste", "Yapıştır"), "paste:", "v"),
      (L("Select All", "Tümünü seç"), "selectAll:", "a"),
    ] {
      ed.addItem(withTitle: name, action: Selector(action), keyEquivalent: key)
    }
    edit.submenu = ed
    let w = NSMenuItem()
    bar.addItem(w)
    let wm = NSMenu(title: L("Window", "Pencere"))
    wm.addItem(
      withTitle: L("Close", "Kapat"), action: #selector(NSWindow.performClose(_:)),
      keyEquivalent: "w")
    w.submenu = wm
    NSApp.mainMenu = bar
  }
  @objc func settings() {
    m.page = .prefs
    show()
  }
  @objc func toggleMini() { mini(!m.miniVisible) }
  func mini(_ show: Bool) {
    UserDefaults.standard.set(show, forKey: "showPet")
    if show {
      alignPet()
      panel.orderFrontRegardless()
      pet.start()
    } else {
      pet.stop()
      panel.orderOut(nil)
    }
    m.miniVisible = show
  }
  @objc func alignPet() {
    if !NSScreen.screens.contains(where: { $0.visibleFrame.intersects(panel.frame) }),
      let screen = NSScreen.main?.visibleFrame
    {
      panel.setFrameOrigin(NSPoint(x: screen.maxX - 167, y: screen.minY + 16))
    }
    pet.confine()
  }
  @objc func show() {
    if window.isMiniaturized { window.deminiaturize(nil) }
    window.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
  }
  @objc func front(_ n: Notification) {
    guard m.state.running, m.state.watchEnabled else { return }
    m.frontID =
      (n.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication)?.bundleIdentifier
    m.react()
  }
  @objc func sleepNow() {
    if m.state.phase == .focus && m.state.running { m.toggle() }
    m.save()
  }
  @objc func wake() { m.tick() }
  func update() {
    guard let b = status?.button else { return }
    let s = m.state
    let title = s.locked ? " " + clock(s.remaining) : ""
    let symbol =
      s.locked
      ? (!s.running ? "pause.circle" : s.phase == .focus ? "timer" : "cup.and.saucer")
      : "pawprint.fill"
    if b.title != title || b.image?.accessibilityDescription != symbol {
      b.title = title
      b.image = NSImage(systemSymbolName: symbol, accessibilityDescription: symbol)
    }
    b.toolTip = "Jerboa Focus · " + m.label
  }
  func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool
  {
    show()
    return true
  }
  func applicationWillTerminate(_ notification: Notification) {
    sleepNow()
  }
}
@main struct Main {
  static func main() {
    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.setActivationPolicy(.regular)
    app.delegate = delegate
    withExtendedLifetime(delegate) { app.run() }
  }
}
