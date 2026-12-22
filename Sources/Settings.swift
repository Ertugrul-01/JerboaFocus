import AppKit
import SwiftUI

struct Prefs: View {
  @ObservedObject var m: Model
  @State private var subject = ""
  var body: some View {
    HStack(spacing: 16) {
      VStack(alignment: .leading, spacing: 12) {
        title("timer", L("Timer", "Süreler"))
        HStack(spacing: 8) {
          ForEach([25, 40, 50, 90], id: \.self) { v in
            let rest = v == 25 ? 5 : v == 90 ? 15 : 10
            let chosen = m.state.minutes == v && m.state.pauseMinutes == rest
            Button {
              m.editing = nil
              m.state.minutes = v
              m.state.pauseMinutes = rest
              m.save()
            } label: {
              Text("\(v) / \(rest)").font(.system(size: 12, weight: .semibold)).frame(
                maxWidth: .infinity
              ).frame(height: 26)
                .foregroundStyle(chosen ? cream : ink).background(
                  chosen ? rust : line, in: Capsule())
            }.buttonStyle(.plain).help(
              L(
                "\(v) minutes of focus and a \(rest)-minute break",
                "\(v) dakika odak ve \(rest) dakika mola"))
          }
        }.disabled(m.state.locked)
        duration(.focus)
        duration(.rest)
        duration(.goal)
        if m.state.locked {
          Text(
            L(
              "Finish the session to change the timer.",
              "Odak ve mola süreleri tur bitince değiştirilebilir.")
          ).font(.caption).foregroundStyle(rust)
        }
        Divider().padding(.vertical, 3)
        title("books.vertical", L("Subjects", "Dersler"))
        HStack {
          TextField(L("New subject", "Yeni ders adı"), text: $subject).textFieldStyle(
            .roundedBorder
          ).onSubmit(add)
          Button(L("Add", "Ekle"), action: add).disabled(!canAdd)
        }
        ScrollView {
          VStack(spacing: 6) {
            ForEach(m.state.courses, id: \.self) { name in
              HStack {
                Button {
                  if !m.state.locked {
                    m.state.course = name
                    m.save()
                  }
                } label: {
                  HStack {
                    Image(systemName: name == m.state.course ? "checkmark.circle.fill" : "circle")
                      .foregroundStyle(rust)
                    Text(subjectTitle(name)).lineLimit(1)
                    Spacer()
                  }.contentShape(Rectangle())
                }.buttonStyle(.plain).disabled(m.state.locked && name != m.state.course)
                if m.state.course != name {
                  remove(L("Remove subject", "Dersi listeden kaldır")) {
                    m.state.courses.removeAll { $0 == name }
                    m.save()
                  }
                }
              }.frame(height: 24)
            }
          }.padding(.trailing, 10)
        }
        Text(
          L(
            "Removing a subject keeps its history.",
            "Listeden kaldırılan derslerin geçmişi korunur.")
        ).font(.caption).foregroundStyle(subtle)
      }.padding(23).frame(width: 393, height: 480).modifier(Card())
      VStack(alignment: .leading, spacing: 10) {
        HStack {
          title("pawprint.fill", "Jerboa")
          Spacer()
          Picker("Language / Dil", selection: $m.language) {
            Text("English").tag(AppLanguage.en)
            Text("Türkçe").tag(AppLanguage.tr)
          }.labelsHidden().pickerStyle(.segmented).frame(width: 154)
        }
        toggle(L("Play a sound when time is up", "Süre bitince ses çal"), \.sound)
        toggle(
          L("Show Jerboa when the timer starts", "Sayaç başlarken Jerboa’yı göster"), \.showMini)
        HStack {
          Text(L("Roam when idle", "Boştayken ekranda gezsin"))
          Spacer()
          Toggle(L("Roam when idle", "Boştayken ekranda gezsin"), isOn: $m.roam).labelsHidden()
            .toggleStyle(.switch).controlSize(.small).tint(accent)
        }
        Divider().padding(.vertical, 4)
        title("eye", L("Distracting apps", "Dikkat dağıtan uygulamalar"))
        toggle(L("React when I switch apps", "Uygulama değişince tepki ver"), \.watchEnabled)
        Text(
          L(
            "Jerboa looks sad if you switch to a listed app during focus. The timer keeps running.",
            "Odak sırasında listedeki uygulamalardan biri öne gelirse Jerboa üzülür. Sayaç çalışmaya devam eder."
          )
        ).font(.system(size: 12)).foregroundStyle(subtle).fixedSize(
          horizontal: false, vertical: true)
        ScrollView {
          VStack(spacing: 6) {
            ForEach(m.state.watch) { app in
              HStack {
                Text(app.name).lineLimit(1)
                Spacer()
                remove(L("Remove app", "Uygulamayı kaldır")) {
                  m.state.watch.removeAll { $0.id == app.id }
                  m.react()
                  m.save()
                }
              }.frame(height: 25)
            }
          }.padding(.trailing, 10)
        }
        Button {
          m.addApp()
        } label: {
          Label(L("Add app", "Uygulama ekle"), systemImage: "plus")
        }
        Text(
          L(
            "Jerboa checks the active app locally. It saves no app history.",
            "Sadece öndeki uygulamanın adı kontrol edilir. Uygulama geçmişi tutulmaz.")
        ).font(.caption).foregroundStyle(subtle).fixedSize(horizontal: false, vertical: true)
      }.padding(23).frame(width: 393, height: 480).modifier(Card())
    }
  }
  var name: String { String(subject.trimmingCharacters(in: .whitespacesAndNewlines).prefix(35)) }
  var canAdd: Bool {
    !name.isEmpty && name.lowercased() != "genel" && name.lowercased() != "general"
      && !m.state.courses.contains(where: {
        subjectTitle($0).localizedCaseInsensitiveCompare(name) == .orderedSame
          || $0.localizedCaseInsensitiveCompare(name) == .orderedSame
      })
  }
  func add() {
    guard canAdd else { return }
    m.state.courses.append(name)
    if !m.state.locked { m.state.course = name }
    subject = ""
    m.save()
  }
  func title(_ i: String, _ t: String) -> some View {
    HStack(spacing: 9) {
      Image(systemName: i).foregroundStyle(rust)
      Text(t)
    }.font(.system(size: 17, weight: .semibold))
  }
  func duration(_ field: MinutesField) -> some View {
    HStack {
      Text(field.name)
      Spacer()
      MinutesInput(m: m, field: field, style: .settings)
    }.frame(height: 25)
  }
  func toggle(_ title: String, _ key: WritableKeyPath<Focus, Bool>) -> some View {
    HStack {
      Text(title)
      Spacer()
      Toggle(
        title,
        isOn: Binding(
          get: { m.state[keyPath: key] },
          set: {
            m.state[keyPath: key] = $0
            m.react()
            m.save()
          })
      )
      .labelsHidden().toggleStyle(.switch).controlSize(.small).tint(accent)
    }
  }
  func remove(_ tip: String, action: @escaping () -> Void) -> some View {
    Button(action: action) { Image(systemName: "minus.circle").foregroundStyle(subtle).padding(2) }
      .buttonStyle(.plain).help(tip).accessibilityLabel(tip)
  }
}
