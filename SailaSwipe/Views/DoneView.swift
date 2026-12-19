import SwiftUI

struct DoneView: View {
    let count: Int
    let freed: Int64
    @EnvironmentObject private var settings: AppSettings
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let theme = settings.theme
        VStack(spacing: 16) {
            HStack(alignment: .bottom, spacing: 6) {
                star(44); star(60); star(44)
            }
            .accessibilityLabel("3 stars")
            Text("Level complete!")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(Color(hex: 0xFFE08A))
            Text("You just freed").font(.subheadline).foregroundStyle(.white.opacity(0.75))
            Text(freed.readableSize)
                .font(.system(size: 60, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
            Text("\(count) items moved to Recently Deleted. You can still get them back there for 30 days.")
                .font(.subheadline).multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.75)).frame(maxWidth: 280)

            HStack(spacing: 8) {
                stat("\(settings.coins)", "coins")
                stat("\(min(settings.questCount, settings.dailyGoal))/\(settings.dailyGoal)", "quest")
            }
            .padding(.top, 8)

            Spacer()
            Button("Keep swiping") { dismiss() }
                .buttonStyle(ChunkyButtonStyle(fill: .white, edge: .black.opacity(0.3), foreground: theme.card))
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(theme.card.ignoresSafeArea())
        .navigationBarBackButtonHidden()
    }

    private func star(_ size: CGFloat) -> some View {
        Image(systemName: "star.fill")
            .font(.system(size: size))
            .foregroundStyle(Brand.gold)
            .shadow(color: Color(hex: 0xB07800), radius: 0, y: 2)
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack {
            Text(value).font(.system(size: 22, weight: .bold, design: .rounded)).foregroundStyle(.white)
            Text(label).font(.caption).foregroundStyle(.white.opacity(0.75))
        }
        .frame(maxWidth: .infinity).padding(.vertical, 14)
        .background(RoundedRectangle(cornerRadius: 14).fill(.white.opacity(0.1)))
    }
}
