import Photos
import SwiftUI

struct SwipeView: View {
    @EnvironmentObject private var library: PhotoLibrary
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var music: MusicPlayer

    @State private var drag: CGSize = .zero
    @State private var savedBytes: Int64 = 0

    private let threshold: CGFloat = 110

    var body: some View {
        let theme = settings.theme
        VStack(spacing: 14) {
            // Coins + combo
            HStack {
                HStack(spacing: 6) {
                    Coin()
                    Text("\(savedBytes.readableSize) saved")
                }
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(Color(hex: 0x5C4A12))
                .padding(.vertical, 4).padding(.horizontal, 10)
                .background(Capsule().fill(Color(hex: 0xFFF8E1)))
                .overlay(Capsule().stroke(Color(hex: 0xF5D77A), lineWidth: 2))
                Spacer()
                Label("Combo ×\(max(library.combo, 1))", systemImage: "flame.fill")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.vertical, 6).padding(.horizontal, 12)
                    .background(Capsule().fill(theme.card))
            }

            // Card stack
            ZStack {
                if let next = library.queue.dropFirst().first {
                    AssetImage(asset: next)
                        .clipShape(RoundedRectangle(cornerRadius: 26))
                        .scaleEffect(0.95).offset(y: 12).opacity(0.6)
                }
                if let current = library.queue.first {
                    card(for: current)
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: "checkmark.seal.fill").font(.system(size: 48)).foregroundStyle(theme.accent)
                        Text("All caught up!").font(.system(size: 22, weight: .bold, design: .rounded))
                    }
                }
            }
            .frame(maxHeight: .infinity)

            HStack {
                Text("← Bin"); Spacer(); Text("Keep →")
            }
            .font(.caption).foregroundStyle(Brand.muted).padding(.horizontal, 6)

            // Buttons
            HStack(spacing: 18) {
                roundButton("arrow.uturn.backward", size: 48, fill: .white, icon: Brand.muted, label: "Undo last swipe") {
                    library.undo()
                }
                .disabled(!library.canUndo)
                roundButton("xmark", size: 68, fill: Brand.delete, icon: .white, edge: Brand.deleteEdge, label: "Move to delete bin") {
                    decide(bin: true)
                }
                roundButton("checkmark", size: 68, fill: theme.accent, icon: .white, edge: .black.opacity(0.4), label: "Keep") {
                    decide(bin: false)
                }
            }
        }
        .padding(.horizontal, 20).padding(.bottom, 16)
        .background(Color(hex: 0xF6F5F2))
        .navigationTitle("Swipe")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    settings.musicOn.toggle()
                    music.setPlaying(settings.musicOn)
                } label: {
                    Image(systemName: settings.musicOn ? "music.note" : "speaker.slash")
                }
                .accessibilityLabel(settings.musicOn ? "Calm music on. Tap to turn off" : "Calm music off. Tap to turn on")
            }
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink { BinView() } label: {
                    Label("\(library.bin.count)", systemImage: "trash").labelStyle(.titleAndIcon)
                }
                .tint(Brand.delete)
            }
        }
        .onAppear { music.setPlaying(settings.musicOn) }
        .onDisappear { music.setPlaying(false) }
    }

    private func card(for asset: PHAsset) -> some View {
        AssetImage(asset: asset)
            .clipShape(RoundedRectangle(cornerRadius: 26))
            .overlay(RoundedRectangle(cornerRadius: 26).stroke(.white, lineWidth: 6))
            .overlay(alignment: .topLeading) { stamp("DELETE", color: Brand.delete).opacity(Double(-drag.width / threshold)) }
            .overlay(alignment: .topTrailing) { stamp("KEEP", color: settings.theme.accent).opacity(Double(drag.width / threshold)) }
            .shadow(color: .black.opacity(0.15), radius: 14, y: 10)
            .rotationEffect(.degrees(Double(drag.width / 18)))
            .offset(x: drag.width, y: drag.height * 0.2)
            .gesture(
                DragGesture()
                    .onChanged { drag = $0.translation }
                    .onEnded { value in
                        if value.translation.width < -threshold { decide(bin: true) }
                        else if value.translation.width > threshold { decide(bin: false) }
                        else { withAnimation(.spring()) { drag = .zero } }
                    }
            )
            .accessibilityLabel("Photo from \(asset.creationDate?.formatted(date: .abbreviated, time: .omitted) ?? "unknown date")")
            .accessibilityAction(named: "Move to bin") { decide(bin: true) }
            .accessibilityAction(named: "Keep") { decide(bin: false) }
    }

    private func stamp(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.system(size: 22, weight: .heavy, design: .rounded))
            .foregroundStyle(color)
            .padding(.horizontal, 10).padding(.vertical, 4)
            .background(RoundedRectangle(cornerRadius: 8).fill(.white.opacity(0.85)))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(color, lineWidth: 3))
            .rotationEffect(.degrees(text == "KEEP" ? 10 : -10))
            .padding(20)
    }

    private func decide(bin: Bool) {
        guard let asset = library.queue.first else { return }
        UIImpactFeedbackGenerator(style: bin ? .medium : .light).impactOccurred()
        withAnimation(.easeOut(duration: 0.25)) { drag = CGSize(width: bin ? -600 : 600, height: 0) }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            if bin {
                savedBytes += asset.fileSize
                library.moveToBin(asset)
                settings.coins += 1
            } else {
                library.keep(asset)
            }
            settings.questCount += 1
            drag = .zero
        }
    }

    private func roundButton(_ icon: String, size: CGFloat, fill: Color, icon iconColor: Color,
                             edge: Color = Color(hex: 0xE2E0DA), label: String,
                             action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: size * 0.38, weight: .bold))
                .foregroundStyle(iconColor)
                .frame(width: size, height: size)
                .background(Circle().fill(fill))
                .background(Circle().fill(edge).offset(y: size > 50 ? 6 : 3))
        }
        .accessibilityLabel(label)
    }
}

/// Loads a PHAsset as an image that fills its frame.
struct AssetImage: View {
    let asset: PHAsset
    @EnvironmentObject private var library: PhotoLibrary
    @State private var image: UIImage?

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color(hex: 0xDDD9D0)
                if let image {
                    Image(uiImage: image).resizable().scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height).clipped()
                }
                if asset.mediaType == .video {
                    Image(systemName: "play.circle.fill").font(.system(size: 44)).foregroundStyle(.white.opacity(0.9))
                }
            }
            .task(id: asset.localIdentifier) { await load(size: geo.size) }
        }
    }

    private func load(size: CGSize) async {
        let scale = UIScreen.main.scale
        let target = CGSize(width: size.width * scale, height: size.height * scale)
        let options = PHImageRequestOptions()
        options.deliveryMode = .opportunistic
        options.isNetworkAccessAllowed = true
        library.imageManager.requestImage(for: asset, targetSize: target, contentMode: .aspectFill, options: options) { img, _ in
            if let img { self.image = img }
        }
    }
}
