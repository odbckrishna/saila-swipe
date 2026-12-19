import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var library: PhotoLibrary
    @EnvironmentObject private var settings: AppSettings

    var body: some View {
        let theme = settings.theme
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    LogoHeader()

                    ThemePicker()

                    // Storage card
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Photos & videos left to review")
                            .font(.footnote).foregroundStyle(.white.opacity(0.75))
                        Text("\(library.queue.count)")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        ProgressView(value: progress)
                            .tint(theme.bar)
                        NavigationLink {
                            SwipeView()
                        } label: {
                            Label("Start swiping", systemImage: "arrow.right")
                                .labelStyle(.titleAndIcon)
                        }
                        .buttonStyle(ChunkyButtonStyle(fill: .white, edge: Color(hex: 0xCFCBC2), foreground: theme.card))
                        .disabled(library.queue.isEmpty)
                    }
                    .padding(20)
                    .background(RoundedRectangle(cornerRadius: 22).fill(theme.card))
                    .background(RoundedRectangle(cornerRadius: 22).fill(.black.opacity(0.28)).offset(y: 6))

                    QuestCard()

                    NavigationLink {
                        DuplicatesView()
                    } label: {
                        HStack(spacing: 12) {
                            Text("2×")
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundStyle(theme.accent)
                                .frame(width: 40, height: 40)
                                .background(RoundedRectangle(cornerRadius: 10).fill(theme.soft))
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Duplicates").font(.system(size: 16, weight: .bold, design: .rounded)).foregroundStyle(Brand.ink)
                                Text("Find similar shots and keep the best").font(.caption).foregroundStyle(Brand.muted)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(Brand.muted)
                        }
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 18).fill(.white))
                        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Brand.line, lineWidth: 2))
                        .background(RoundedRectangle(cornerRadius: 18).fill(Color(hex: 0xE4E1D9)).offset(y: 4))
                    }

                    NavigationLink {
                        BinView()
                    } label: {
                        HStack {
                            Label("Delete bin", systemImage: "trash")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundStyle(Brand.ink)
                            Spacer()
                            Text("\(library.bin.count) items · \(library.binBytes.readableSize) ›")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Brand.delete)
                        }
                        .padding(.horizontal, 16)
                        .frame(minHeight: 54)
                        .background(RoundedRectangle(cornerRadius: 16).fill(.white))
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Brand.line, lineWidth: 2))
                        .background(RoundedRectangle(cornerRadius: 16).fill(Color(hex: 0xE4E1D9)).offset(y: 4))
                    }

                    if library.authorization == .denied || library.authorization == .restricted {
                        Text("Saila Swipe needs access to your photos. Turn it on in Settings › Privacy › Photos.")
                            .font(.footnote).foregroundStyle(Brand.muted)
                    }
                }
                .padding(20)
            }
            .background(Color.white)
        }
    }

    private var progress: Double {
        let total = library.queue.count + library.reviewedCount
        return total == 0 ? 0 : Double(library.reviewedCount) / Double(total)
    }
}

/// The Saila Swipe wordmark: "Saila" in glossy orange, "Swipe" in glossy blue,
/// with a soft raised shadow, plus the smiling photo-card mascot.
struct LogoHeader: View {
    var body: some View {
        HStack(spacing: 12) {
            Mascot().frame(width: 64, height: 64)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 8) {
                    glossy("Saila", top: Color(hex: 0xFFC08A), mid: Brand.orange, bottom: Brand.orangeDeep)
                    glossy("Swipe", top: Brand.blueLight, mid: Color(hex: 0x3B6FE6), bottom: Brand.blue)
                }
                Text("Swipe left to clear, right to keep")
                    .font(.footnote).foregroundStyle(Brand.muted)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Saila Swipe")
    }

    private func glossy(_ text: String, top: Color, mid: Color, bottom: Color) -> some View {
        Text(text)
            .font(.system(size: 34, weight: .heavy, design: .rounded))
            .foregroundStyle(LinearGradient(colors: [top, mid, bottom], startPoint: .top, endPoint: .bottom))
            .shadow(color: .white, radius: 0, x: 0, y: 1)
            .shadow(color: bottom.opacity(0.35), radius: 3, x: 0, y: 3)
    }
}

struct Mascot: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(LinearGradient(colors: [Color(hex: 0xBFD3FF), Color(hex: 0x5B8DEF)], startPoint: .top, endPoint: .bottom))
                .frame(width: 38, height: 46).rotationEffect(.degrees(12)).offset(x: 10, y: -4)
            RoundedRectangle(cornerRadius: 13)
                .fill(LinearGradient(colors: [Color(hex: 0xFFC08A), Brand.orange, Color(hex: 0xF26A12)], startPoint: .top, endPoint: .bottom))
                .overlay(RoundedRectangle(cornerRadius: 13).stroke(Color(hex: 0xE25E0A), lineWidth: 1.5))
                .overlay(alignment: .topLeading) {
                    Capsule().fill(.white.opacity(0.6)).frame(width: 20, height: 8).rotationEffect(.degrees(-20)).offset(x: 6, y: 6)
                }
                .overlay {
                    VStack(spacing: 5) {
                        HStack(spacing: 10) {
                            Circle().frame(width: 6, height: 6)
                            Circle().frame(width: 6, height: 6)
                        }
                        Smile().stroke(style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
                            .frame(width: 12, height: 5)
                    }
                    .foregroundStyle(Color(hex: 0x3B1A05))
                    .offset(y: 4)
                }
                .frame(width: 40, height: 48).rotationEffect(.degrees(-8)).offset(x: -6, y: 4)
        }
        .accessibilityHidden(true)
    }
}

struct ThemePicker: View {
    @EnvironmentObject private var settings: AppSettings

    var body: some View {
        HStack {
            Text("Theme: ").foregroundStyle(Brand.muted) + Text(settings.theme.id).bold()
            Spacer()
            ForEach(AppTheme.all) { theme in
                let selected = theme.id == settings.themeName
                Button {
                    withAnimation { settings.themeName = theme.id }
                } label: {
                    Circle()
                        .fill(LinearGradient(stops: [.init(color: theme.bar, location: 0.5), .init(color: theme.card, location: 0.5)],
                                             startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 28, height: 28)
                        .overlay(Circle().stroke(selected ? Brand.ink : Brand.line, lineWidth: selected ? 2 : 1).padding(selected ? -4 : 0))
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("\(theme.id) theme")
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .font(.footnote)
    }
}

struct QuestCard: View {
    @EnvironmentObject private var settings: AppSettings

    var body: some View {
        HStack(spacing: 12) {
            Coin(size: 36)
            VStack(alignment: .leading, spacing: 4) {
                Text("Today's quest").font(.system(size: 16, weight: .bold, design: .rounded))
                Text("Clear \(settings.dailyGoal) photos · \(min(settings.questCount, settings.dailyGoal)) / \(settings.dailyGoal)")
                    .font(.caption).foregroundStyle(Color(hex: 0x5C4A12))
                ProgressView(value: Double(min(settings.questCount, settings.dailyGoal)), total: Double(settings.dailyGoal))
                    .tint(settings.theme.accent)
            }
            Text("+50").font(.system(size: 15, weight: .bold, design: .rounded)).foregroundStyle(Color(hex: 0x8A5A00))
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 18).fill(Color(hex: 0xFFF8E1)))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color(hex: 0xF5D77A), lineWidth: 2))
        .background(RoundedRectangle(cornerRadius: 18).fill(Color(hex: 0xEBC65A)).offset(y: 4))
    }
}

struct Coin: View {
    var size: CGFloat = 20
    var body: some View {
        ZStack {
            Circle().fill(Brand.gold)
            Circle().stroke(Color(hex: 0xB07800), lineWidth: size * 0.08)
            Circle().stroke(Color(hex: 0xFFE08A), lineWidth: size * 0.06).padding(size * 0.22)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

struct Smile: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY),
                       control: CGPoint(x: rect.midX, y: rect.maxY * 2))
        return p
    }
}
