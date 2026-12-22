import SwiftUI

struct MinutesInput: View {
  enum Style { case clockFace, breakLabel, settings }
  @ObservedObject var m: Model
  let field: MinutesField
  let style: Style
  @FocusState private var focused: Bool
  private var large: Bool { style == .clockFace }
  private var value: Int { m.state[keyPath: field.key] }
  private var editing: Bool { m.editing == field }
  private var invalid: Bool { editing && !m.draft.isEmpty && field.parse(m.draft) == nil }
  private var unit: String { style == .breakLabel ? L("min break", "dk mola") : L("min", "dk") }
  private var label: String { L("\(field.name) in minutes", "\(field.name) süresi, dakika") }
  var body: some View {
    Group {
      if editing {
        HStack(alignment: .firstTextBaseline, spacing: large ? 10 : 4) {
          TextField(
            "", text: $m.draft, prompt: Text(String(value)).foregroundColor(subtle.opacity(0.6))
          )
          .textFieldStyle(.plain).focused($focused)
          .font(.system(size: large ? 72 : 14, weight: .medium, design: .rounded))
          .monospacedDigit().multilineTextAlignment(.trailing)
          .frame(width: large ? 154 : 38)
          .foregroundStyle(invalid ? Color.red : ink)
          .accessibilityLabel(label)
          .onAppear { DispatchQueue.main.async { if editing { focused = true } } }
          .onChange(of: focused) { _, active in
            if !active && editing { m.completeMinutes() }
          }
          .onSubmit {
            if invalid {
              NSSound.beep()
              focused = true
            } else {
              m.completeMinutes()
            }
          }
          .onExitCommand { m.editing = nil }
          Text(unit).font(.system(size: large ? 25 : 13, weight: .medium)).foregroundStyle(rust)
        }
        .padding(.horizontal, large ? 16 : 7)
        .frame(height: large ? 94 : 24)
        .background(cream.opacity(0.8), in: RoundedRectangle(cornerRadius: large ? 15 : 7))
        .overlay(
          RoundedRectangle(cornerRadius: large ? 15 : 7).stroke(
            invalid ? Color.red : rust, lineWidth: 1.4)
        )
        .overlay(alignment: .topTrailing) {
          if invalid {
            Text(L("1–\(field.limit) min", "1–\(field.limit) dk")).font(
              .system(size: 11, weight: .bold)
            ).foregroundStyle(.white)
              .padding(.horizontal, 6).padding(.vertical, 2).background(rust, in: Capsule())
              .offset(x: large ? 0 : -82, y: large ? -14 : 4)
          }
        }
      } else {
        Button {
          m.completeMinutes()
          m.draft = ""
          m.editing = field
        } label: {
          if large {
            Text(clock(m.state.remaining)).font(
              .system(size: m.state.remaining >= 6000 ? 76 : 88, weight: .medium, design: .rounded)
            )
            .monospacedDigit().tracking(-3).padding(.leading, -3)
            .contentShape(Rectangle())
          } else {
            HStack(spacing: 5) {
              Text("\(value) \(unit)").font(.system(size: 14, weight: .medium)).monospacedDigit()
              if field.enabled(in: m.state) {
                Image(systemName: "pencil").font(.system(size: 11)).foregroundStyle(rust)
              }
            }.padding(.horizontal, 8).frame(height: 24)
              .background(
                style == .settings ? paper : cream.opacity(0.5),
                in: RoundedRectangle(cornerRadius: 7)
              )
              .contentShape(Rectangle())
          }
        }.buttonStyle(.plain).disabled(!field.enabled(in: m.state))
          .accessibilityLabel(label).accessibilityValue("\(value)")
          .help(
            L(
              "Click to enter minutes (1–\(field.limit))",
              "Dakika yazmak için tıkla (1–\(field.limit))"))
      }
    }.frame(height: large ? 98 : 25)
  }
}
