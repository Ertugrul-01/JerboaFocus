import AppKit
import SwiftUI

extension Color {
  init(_ hex: Int) {
    self.init(
      red: Double((hex >> 16) & 255) / 255, green: Double((hex >> 8) & 255) / 255,
      blue: Double(hex & 255) / 255)
  }
}
let ink = Color(0x39241B)
let subtle = Color(0x786558)
let rust = Color(0xA3431C)
let paper = Color(0xFBF7EF)
let line = Color(0xEAE0D2)
let accent = Color(0xD45E24)
let cream = Color(0xFFFDF8)

struct Track: View {
  var value: Double
  var color = accent
  var base = line
  var body: some View {
    GeometryReader { g in
      Capsule().fill(base).overlay(alignment: .leading) {
        Capsule().fill(color).frame(width: g.size.width * min(1, max(0, value)))
      }
    }.frame(height: 6)
  }
}
struct Card: ViewModifier {
  func body(content: Content) -> some View {
    content.background(cream, in: RoundedRectangle(cornerRadius: 21))
      .overlay(RoundedRectangle(cornerRadius: 21).stroke(line, lineWidth: 1))
  }
}
struct Glyph: View {
  var icon: String
  var color = rust
  var body: some View {
    Image(systemName: icon).font(.system(size: 17, weight: .semibold))
      .frame(width: 38, height: 38).foregroundStyle(color).background(
        color.opacity(0.09), in: Circle())
  }
}
struct Root: View {
  @ObservedObject var m: Model
  var body: some View {
    VStack(spacing: 0) {
      HStack(spacing: 16) {
        Text("Jerboa").font(.system(size: 21, weight: .bold, design: .serif))
          + Text(" Focus").font(.system(size: 21, weight: .medium, design: .serif)).foregroundColor(
            rust)
        Spacer()
        HStack(spacing: 3) {
          ForEach(Page.allCases, id: \.self) { page in
            Button {
              m.page = page
            } label: {
              Text(page.title).font(.system(size: 13, weight: .semibold))
                .padding(.horizontal, 16).frame(height: 30)
                .foregroundStyle(m.page == page ? cream : subtle)
                .background(m.page == page ? ink : .clear, in: Capsule())
                .contentShape(Capsule())
            }.buttonStyle(.plain)
          }
        }.padding(4).background(Color(0xF1EADF), in: Capsule())
        Divider().frame(height: 22)
        FriendshipButton(m: m)
        Button {
          m.mini?(!m.miniVisible)
        } label: {
          Image(systemName: m.miniVisible ? "pawprint.fill" : "pawprint").font(
            .system(size: 18, weight: .medium)
          ).frame(width: 30, height: 35)
        }.buttonStyle(.plain).foregroundStyle(m.miniVisible ? rust : ink)
          .help(
            m.miniVisible
              ? L("Hide desktop companion", "Masaüstündeki Jerboa’yı gizle")
              : L("Show desktop companion", "Jerboa’yı masaüstünde göster")
          )
          .accessibilityLabel(L("Desktop companion", "Masaüstü arkadaşı"))
      }.padding(.leading, 68).frame(height: 70)
      Group {
        switch m.page {
        case .timer: Home(m: m)
        case .report: Report(m: m)
        case .prefs: Prefs(m: m)
        }
      }.frame(width: 802, height: 480)
    }.padding(.horizontal, 24).padding(.bottom, 24)
      .frame(width: 850, height: 574).foregroundStyle(ink).background(paper)
      .overlay(alignment: .bottom) {
        if let error = m.error {
          Text(error).foregroundStyle(.white).padding(8).background(.red, in: Capsule()).padding(4)
        }
      }
      .onTapGesture { m.completeMinutes() }
      .environment(\.colorScheme, .light).environment(
        \.locale, Locale(identifier: m.language.rawValue)
      ).ignoresSafeArea()
  }
}
struct Home: View {
  @ObservedObject var m: Model
  @State var showCourses = false
  var s: Focus { m.state }
  var today: Day { s.day(m.now) }
  var body: some View {
    VStack(spacing: 16) {
      ZStack(alignment: .topLeading) {
        Image(nsImage: Art.scenery).resizable().scaledToFill().frame(width: 802, height: 339)
          .clipped()
        LinearGradient(
          colors: [Color(0xFFF0C7).opacity(0.38), .clear], startPoint: .leading, endPoint: .center)
        VStack(alignment: .leading, spacing: 0) {
          Button {
            m.completeMinutes()
            showCourses.toggle()
          } label: {
            HStack(spacing: 9) {
              Image(systemName: "book.closed.fill").foregroundStyle(rust)
              Text(subjectTitle(s.course)).lineLimit(1).truncationMode(.tail)
              Image(systemName: s.locked ? "lock.fill" : "chevron.down").font(
                .system(size: 10, weight: .bold)
              ).foregroundStyle(subtle)
            }.font(.system(size: 14, weight: .semibold)).padding(.horizontal, 14).frame(height: 36)
              .background(cream.opacity(0.8), in: Capsule())
          }.buttonStyle(.plain).disabled(s.locked).help(
            s.locked
              ? L("End the session to change subjects", "Dersi değiştirmek için turu bitir")
              : L("Choose subject", "Ders seç")
          )
          .popover(isPresented: $showCourses, arrowEdge: .bottom) {
            VStack(alignment: .leading, spacing: 4) {
              ScrollView {
                VStack(spacing: 3) {
                  ForEach(s.courses, id: \.self) { name in
                    Button {
                      m.state.course = name
                      m.save()
                      showCourses = false
                    } label: {
                      HStack {
                        Text(subjectTitle(name)).lineLimit(1)
                        Spacer()
                        if name == s.course { Image(systemName: "checkmark") }
                      }.padding(7).contentShape(Rectangle())
                    }.buttonStyle(.plain)
                  }
                }
              }.frame(height: CGFloat(min(s.courses.count, 6) * 34))
              Divider()
              Button(L("Edit subjects…", "Dersleri düzenle…")) {
                showCourses = false
                m.page = .prefs
              }.buttonStyle(.plain).padding(7).foregroundStyle(rust)
            }.padding(10).frame(width: 214).environment(\.colorScheme, .light)
          }
          Text(
            m.editing == .focus ? L("Focus time · 1–180 min", "Odak süresi · 1–180 dk") : m.label
          ).font(.system(size: 15, weight: .semibold)).foregroundStyle(rust).lineLimit(1).padding(
            .top, 26)
          if s.locked {
            Text(clock(s.remaining)).font(
              .system(size: s.remaining >= 6000 ? 76 : 88, weight: .medium, design: .rounded)
            )
            .monospacedDigit().tracking(-3).frame(height: 98).padding(.leading, -3)
          } else {
            MinutesInput(m: m, field: .focus, style: .clockFace)
          }
          Track(value: s.elapsed / s.duration, color: rust, base: ink.opacity(0.13)).frame(
            width: 260
          ).padding(.top, 6)
          HStack(spacing: 12) {
            Button {
              m.toggle()
            } label: {
              HStack(spacing: 10) {
                Image(systemName: s.running ? "pause.fill" : "play.fill").font(.system(size: 14))
                Text(m.action)
              }
              .font(.system(size: 16, weight: .semibold)).foregroundStyle(cream)
              .frame(width: 166, height: 49).background(ink, in: Capsule()).contentShape(Capsule())
            }.buttonStyle(.plain).keyboardShortcut(.space, modifiers: [])
            if s.locked {
              Button {
                m.finish()
              } label: {
                Label(
                  s.phase == .rest ? L("Skip break", "Molayı geç") : L("End", "Bitir"),
                  systemImage: s.phase == .rest ? "forward.end.fill" : "stop.fill"
                )
                .padding(.horizontal, 16).frame(height: 46).background(
                  cream.opacity(0.82), in: Capsule())
              }.font(.system(size: 14, weight: .medium)).buttonStyle(.plain).help(
                L("Keep the time already focused", "Geçen çalışma süresi korunur"))
            } else {
              MinutesInput(m: m, field: .rest, style: .breakLabel)
            }
          }.padding(.top, 29)
        }.padding(.leading, 40).padding(.top, 34).frame(maxWidth: 380, alignment: .leading)
      }.frame(width: 802, height: 339).clipShape(RoundedRectangle(cornerRadius: 23))
      HStack(spacing: 0) {
        VStack(alignment: .leading, spacing: 14) {
          HStack(spacing: 12) {
            Glyph(icon: "target")
            VStack(alignment: .leading, spacing: 5) {
              Text(L("Focus today", "Bugünkü odak")).foregroundStyle(subtle)
              HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(length(today.total)).font(.system(size: 21, weight: .bold, design: .rounded))
                Text("/ " + length(Double(s.goalMinutes * 60))).foregroundStyle(subtle)
              }.lineLimit(1).minimumScaleFactor(0.85)
            }
          }
          Track(value: today.total / Double(s.goalMinutes * 60)).frame(width: 236)
        }.frame(width: 294)
        Divider().frame(height: 72)
        metric(
          "flame.fill", L("Daily streak", "Çalışma serisi"), dayCount(s.streak(m.now)),
          L("Completed today · \(today.rounds)", "Bugün \(today.rounds) tam tur"), Color(0xC34A1B))
        Divider().frame(height: 72)
        metric("leaf.fill", L("Treats", "Yem"), treatCount(s.treats), s.rank, Color(0x9F6607))
      }.font(.system(size: 13, weight: .medium)).frame(width: 802, height: 125).modifier(Card())
    }
  }
  func metric(_ i: String, _ title: String, _ value: String, _ note: String, _ color: Color)
    -> some View
  {
    HStack(alignment: .top, spacing: 12) {
      Glyph(icon: i, color: color)
      VStack(alignment: .leading, spacing: 5) {
        Text(title).foregroundStyle(subtle)
        Text(value).font(.system(size: 21, weight: .bold, design: .rounded)).monospacedDigit()
        Text(note).font(.system(size: 12, weight: .medium)).foregroundStyle(subtle).padding(.top, 3)
      }
    }.frame(maxWidth: .infinity)
  }
}

struct Report: View {
  @ObservedObject var m: Model
  var body: some View {
    let week = m.state.week(m.now)
    let totals = week.reduce(into: [String: Double]()) { acc, pair in
      for (c, t) in pair.1.time { acc[c, default: 0] += t }
    }.sorted { $0.value > $1.value }
    let goal = Double(m.state.goalMinutes * 60)
    let peak = max(week.map { $0.1.total }.max() ?? 0, goal)
    let total = week.reduce(0.0) { $0 + $1.1.total }
    let rounds = week.reduce(0) { $0 + $1.1.rounds }
    VStack(spacing: 16) {
      HStack(spacing: 16) {
        VStack(alignment: .leading, spacing: 12) {
          HStack {
            Text(L("Last 7 days", "Son 7 gün")).font(.system(size: 18, weight: .semibold))
            Spacer()
            Text(sessionCount(rounds)).foregroundStyle(subtle)
          }
          Text(length(total)).font(.system(size: 36, weight: .bold, design: .rounded))
          HStack(alignment: .bottom, spacing: 0) {
            ForEach(0..<7, id: \.self) { i in
              let day = week[i]
              let value = day.1.total
              let weekday = Focus.cal.component(.weekday, from: day.0)
              VStack(spacing: 10) {
                Text(value > 0 ? length(value) : "–").font(.system(size: 11, weight: .medium))
                  .lineLimit(1).minimumScaleFactor(0.72)
                Capsule().fill(i == 6 ? accent : Color(0xEDB273)).frame(
                  width: 28, height: max(4, 137 * value / peak))
                Text(
                  i == 6
                    ? L("Today", "Bugün")
                    : [
                      L("Sun", "Paz"), L("Mon", "Pzt"), L("Tue", "Sal"), L("Wed", "Çar"),
                      L("Thu", "Per"), L("Fri", "Cum"), L("Sat", "Cmt"),
                    ][weekday - 1]
                ).font(.system(size: 12, weight: i == 6 ? .bold : .medium)).foregroundStyle(
                  i == 6 ? rust : subtle)
              }.frame(maxWidth: .infinity)
            }
          }.frame(height: 194, alignment: .bottom)
        }.padding(24).frame(width: 478, height: 337).modifier(Card())
        VStack(alignment: .leading, spacing: 15) {
          Text(L("By subject", "Ders dağılımı")).font(.system(size: 18, weight: .semibold))
          Text(L("Last 7 days", "Son 7 gün")).foregroundStyle(subtle)
          if totals.isEmpty {
            Spacer()
            VStack(spacing: 12) {
              Image(systemName: "books.vertical").font(.system(size: 32)).foregroundStyle(rust)
              Text(
                L(
                  "Your time by subject will appear here after your first session.",
                  "İlk çalışmandan sonra ders sürelerin burada görünecek.")
              ).multilineTextAlignment(.center).foregroundStyle(subtle)
            }.frame(maxWidth: .infinity)
            Spacer()
          } else {
            ScrollView {
              VStack(spacing: 17) {
                ForEach(totals.indices, id: \.self) { i in
                  VStack(spacing: 7) {
                    HStack {
                      Text(subjectTitle(totals[i].key)).lineLimit(1)
                      Spacer()
                      Text(length(totals[i].value)).bold()
                    }
                    Track(value: totals[i].value / max(1, total))
                  }
                }
              }.padding(.trailing, 8)
            }
          }
        }.padding(24).frame(width: 308, height: 337, alignment: .topLeading).modifier(Card())
      }
      HStack(spacing: 20) {
        Image(systemName: "leaf.fill").font(.system(size: 27)).foregroundStyle(rust).frame(
          width: 64, height: 64
        ).background(.white.opacity(0.55), in: Circle())
        VStack(alignment: .leading, spacing: 8) {
          Text(m.state.rank + "  ·  " + treatCount(m.state.treats)).font(
            .system(size: 19, weight: .bold, design: .rounded))
          Text(
            L(
              "Earn one treat per focused minute. Focus for at least a minute each day to keep your streak.",
              "Her odak dakikası 1 yem kazandırır. Serini sürdürmek için her gün en az 1 dakika çalış."
            )
          ).foregroundStyle(subtle)
          if let next = m.state.nextRank {
            Text(
              L(
                "\(treatCount(next-m.state.treats)) to the next rank",
                "Sonraki unvana \(next-m.state.treats) yem kaldı.")
            ).foregroundStyle(rust).fontWeight(.semibold)
          }
        }
        Spacer()
      }.padding(.horizontal, 25).frame(width: 802, height: 127).background(
        Color(0xFBE9C7), in: RoundedRectangle(cornerRadius: 21))
    }
  }
}
