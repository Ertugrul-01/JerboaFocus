import SwiftUI

struct FriendshipButton: View {
  @ObservedObject var m: Model
  @State private var open = false
  private let rose = Color(0xB83F3A)
  var body: some View {
    let bond = m.state.bond
    Button {
      m.completeMinutes()
      open.toggle()
    } label: {
      HStack(spacing: 6) {
        Image(systemName: "heart.fill").foregroundStyle(rose)
        Text(L("Level \(bond.level)", "Seviye \(bond.level)")).monospacedDigit()
      }.font(.system(size: 13, weight: .semibold))
        .padding(.horizontal, 12).frame(height: 32)
        .background(Color(0xF8E4D6), in: Capsule()).contentShape(Capsule())
    }.buttonStyle(.plain)
      .help(
        L(
          "Friendship · \(bond.name) · Show reactions",
          "Arkadaşlık · \(bond.name) · Tepkileri göster")
      )
      .accessibilityLabel(
        L(
          "Friendship · \(bond.name) · Level \(bond.level)",
          "Arkadaşlık · \(bond.name) · Seviye \(bond.level)")
      )
      .popover(isPresented: $open, arrowEdge: .bottom) {
        VStack(alignment: .leading, spacing: 14) {
          HStack(spacing: 11) {
            Glyph(icon: "heart.fill", color: rose)
            VStack(alignment: .leading, spacing: 2) {
              Text(L("Friendship with Jerboa", "Jerboa ile arkadaşlık")).font(
                .system(size: 12, weight: .medium)
              ).foregroundStyle(subtle)
              Text(bond.name).font(.system(size: 20, weight: .bold, design: .rounded))
            }
            Spacer()
            Text(L("Level \(bond.level)", "Seviye \(bond.level)")).font(
              .system(size: 12, weight: .bold)
            ).foregroundStyle(rose)
          }
          VStack(alignment: .leading, spacing: 7) {
            HStack {
              Text(L("Focused together", "Birlikte odaklandınız"))
              Spacer()
              Text(length(Double(bond.minutes) * 60)).fontWeight(.bold)
            }
            Track(value: bond.progress, color: rose)
            if let target = bond.next {
              Text(
                L(
                  "\(length(Double(target.minutes-bond.minutes)*60)) until \(target.name)",
                  "\(target.name) seviyesine \(length(Double(target.minutes-bond.minutes)*60)) kaldı."
                )
              )
              .foregroundStyle(subtle)
            } else {
              Text(L("You reached the highest level.", "En yüksek seviyeye ulaştınız."))
                .foregroundStyle(rose)
            }
          }.font(.system(size: 13, weight: .medium))
          Divider()
          Text(L("Desktop reactions", "Masaüstü tepkileri")).font(.system(size: 14, weight: .bold))
          LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
            ForEach(PetAction.allCases, id: \.self) { action in
              let available = bond.level >= action.unlock
              Button {
                open = false
                m.request(action)
              } label: {
                HStack(spacing: 6) {
                  Image(systemName: available ? action.icon : "lock.fill")
                    .foregroundStyle(available ? rose : subtle)
                  Text(action.title).lineLimit(1).minimumScaleFactor(0.85)
                  Spacer(minLength: 0)
                  if !available {
                    Text("\(action.unlock)").font(.caption.bold()).foregroundStyle(subtle)
                  }
                }.font(.system(size: 12, weight: .semibold)).padding(.horizontal, 9).frame(
                  height: 33
                )
                .background(
                  available ? Color(0xFAE8DB) : Color(0xF0EBE3),
                  in: RoundedRectangle(cornerRadius: 10)
                )
                .contentShape(Rectangle())
              }.buttonStyle(.plain).disabled(!available || m.state.locked)
                .help(
                  available
                    ? L("Show on desktop", "Masaüstünde göster")
                    : L(
                      "Level \(action.unlock) · \(Friendship.tiers[action.unlock-1].minutes) min",
                      "Seviye \(action.unlock) · \(Friendship.tiers[action.unlock-1].minutes) dk"))
            }
          }
          Text(
            m.state.locked
              ? L(
                "Reactions are available between sessions. Jerboa holds the scroll while the timer runs.",
                "Tepkiler için turu bitir. Sayaç çalışırken parşömen görünür.")
              : L(
                "Every focused minute counts. Your level stays with you when you take time off.",
                "Odaklandığın her dakika sayılır. Ara verince seviyen düşmez.")
          )
          .font(.system(size: 12)).foregroundStyle(subtle).fixedSize(
            horizontal: false, vertical: true)
        }.padding(19).frame(width: 349).foregroundStyle(ink).background(paper)
          .environment(\.colorScheme, .light)
      }
  }
}
