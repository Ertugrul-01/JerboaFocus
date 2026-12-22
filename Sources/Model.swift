import AppKit
import Foundation
import SwiftUI
import UniformTypeIdentifiers

enum Page: CaseIterable {
  case timer, report, prefs
  var title: String {
    switch self {
    case .timer: return L("Focus", "Odak")
    case .report: return L("Stats", "İstatistik")
    case .prefs: return L("Settings", "Ayarlar")
    }
  }
}
enum Mood {
  case idle
  var order: [Int] {
    [0, 0, 0, 0, 1, 1, 2, 3, 4, 5, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0]
  }
}
enum Art {
  static var base: URL { Bundle.main.resourceURL! }
  static let scenery = NSImage(contentsOf: base.appendingPathComponent("sand.png"))!
}

final class Model: ObservableObject {
  var languageChanged: (() -> Void)?
  @Published var language = AppLanguage.current {
    didSet {
      AppLanguage.current = language
      UserDefaults.standard.set(language.rawValue, forKey: "language")
      completeMinutes()
      cheer = nil
      react()
      languageChanged?()
    }
  }
  @Published var state = Focus()
  @Published var now = Date()
  @Published var editing: MinutesField?
  @Published var draft = ""
  func completeMinutes() {
    guard let field = editing else { return }
    editing = nil
    guard field.enabled(in: state), let n = field.parse(draft), n != state[keyPath: field.key]
    else { return }
    state[keyPath: field.key] = n
    save()
  }
  @Published var page = Page.timer {
    willSet { completeMinutes() }
  }
  @Published var appName: String?
  @Published var cheer: String?
  @Published var error: String?
  @Published var miniVisible = false
  var display: (() -> Void)?
  var mini: ((Bool) -> Void)?
  var updateMenu: (() -> Void)?
  var animate: ((PetAction) -> Void)?
  func request(_ action: PetAction) {
    guard !state.locked, state.bond.actions.contains(action) else { return }
    if !miniVisible { mini?(true) }
    animate?(action)
  }
  func greetLevel(_ old: Int) {
    let bond = state.bond
    guard old < bond.level else { return }
    celebrate(L("New level · ", "Yeni seviye · ") + bond.name)
    if let unlocked = bond.actions.last { animate?(unlocked) }
  }
  var store: URL?
  var lastSave = Date()
  var cheerToken = 0
  var nextDayCheck = Date()
  var frontID: String?
  @Published var roam: Bool = UserDefaults.standard.object(forKey: "roaming") as? Bool ?? false {
    didSet { UserDefaults.standard.set(roam, forKey: "roaming") }
  }
  var label: String {
    if let name = appName {
      return L("\(name) is open · Ready to focus?", "\(name) açık · Derse dönelim mi?")
    }
    if let s = cheer { return s }
    if state.phase == .rest {
      return state.running ? L("Break time", "Mola zamanı") : L("Break paused", "Mola duraklatıldı")
    }
    return state.running
      ? L("Focusing", "Odaklanıyorsun")
      : (state.locked ? L("Paused", "Duraklatıldı") : L("Focus time", "Odak süresi"))
  }
  var action: String {
    state.running
      ? L("Pause", "Duraklat")
      : (state.locked ? L("Resume", "Devam et") : L("Start focus", "Odaklan"))
  }
  var fileURL: URL {
    FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
      .appendingPathComponent("JerboaFocus/data.json")
  }
  func load() {
    let url = fileURL
    if FileManager.default.fileExists(atPath: url.path) {
      do {
        let saved = try JSONDecoder().decode(Focus.self, from: Data(contentsOf: url))
        guard saved.valid else { throw CocoaError(.fileReadCorruptFile) }
        state = saved
      } catch {
        self.error = L(
          "Could not read the data file. Saving is disabled to protect it.",
          "Kayıt okunamadı. Dosyayı korumak için kayıt durduruldu.")
        return
      }
    }
    store = url
    tick()
    save()
  }
  func save() {
    guard let dest = store else { return }
    do {
      try FileManager.default.createDirectory(
        at: dest.deletingLastPathComponent(), withIntermediateDirectories: true)
      try JSONEncoder().encode(state).write(to: dest, options: .atomic)
      if error != nil { error = nil }
      lastSave = Date()
    } catch {
      self.error = L(
        "Could not save. Check disk space and permissions.",
        "Kayıt yazılamadı. Ayarlarını ve disk alanını kontrol et.")
    }
    updateMenu?()
  }
  func tick() {
    let t = Date()
    if !state.running {
      if t >= nextDayCheck {
        if Focus.key(now) != Focus.key(t) { now = t }
        nextDayCheck = t.addingTimeInterval(10)
      }
      return
    }
    let before = state.levelAtStart
    let events = state.advance(t)
    now = t
    react()
    updateMenu?()
    if !events.isEmpty {
      if state.sound { NSSound(named: "Glass")?.play() }
      if events.contains(.ready) {
        celebrate(L("Break over · Start when ready", "Mola bitti · Hazırsan başla"))
      } else if events.contains(.goal) {
        celebrate(L("Daily goal reached!", "Günlük hedef tamam!"))
      } else {
        celebrate(L("Session complete · Take a break", "Tur tamam · Mola zamanı"))
      }
      if state.showMini && (events.contains(.rest) || events.contains(.ready)) { mini?(true) }
      if events.contains(.rest) { greetLevel(before) }
      NSApp.requestUserAttention(.informationalRequest)
    }
    if !events.isEmpty || t.timeIntervalSince(lastSave) >= 15 { save() }
  }
  func react() {
    let n = state.distraction(frontID)
    if n != appName { appName = n }
  }
  func toggle() {
    if let field = editing, !draft.isEmpty, field.parse(draft) == nil {
      NSSound.beep()
      return
    }
    completeMinutes()
    let t = Date()
    if state.running {
      state.pause(t)
    } else {
      if state.showMini && !miniVisible { mini?(true) }
      if state.watchEnabled { frontID = NSWorkspace.shared.frontmostApplication?.bundleIdentifier }
      state.start(t)
    }
    now = t
    cheer = nil
    react()
    save()
  }
  func finish() {
    let before = state.levelAtStart
    now = Date()
    state.finish(now)
    cheer = nil
    react()
    save()
    greetLevel(before)
  }
  func celebrate(_ text: String) {
    cheerToken += 1
    let id = cheerToken
    cheer = text
    DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) { [weak self] in
      if self?.cheerToken == id { self?.cheer = nil }
    }
  }
  func addApp() {
    let p = NSOpenPanel()
    p.directoryURL = URL(fileURLWithPath: "/Applications")
    p.allowedContentTypes = [.applicationBundle]
    p.canChooseDirectories = false
    p.allowsMultipleSelection = true
    p.prompt = L("Add", "Ekle")
    guard p.runModal() == .OK else { return }
    for url in p.urls {
      guard let b = Bundle(url: url), let id = b.bundleIdentifier,
        id != Bundle.main.bundleIdentifier,
        !state.watch.contains(where: { $0.id == id })
      else { continue }
      let name =
        (b.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String)
        ?? url.deletingPathExtension().lastPathComponent
      state.watch.append(Watch(id: id, name: name))
    }
    react()
    save()
  }
}
