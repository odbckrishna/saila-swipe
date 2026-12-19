import Photos
import SwiftUI

/// Similar shots grouped together. The best one in each group is kept;
/// tap any photo to keep that one instead. One tap sends all the extras
/// to the delete bin.
struct DuplicatesView: View {
    @EnvironmentObject private var library: PhotoLibrary
    @EnvironmentObject private var settings: AppSettings
    @StateObject private var finder = DuplicateFinder()

    var body: some View {
        let theme = settings.theme
        VStack(spacing: 14) {
            Text("We keep the sharpest shot in each group. Tap any photo to swap which one stays.")
                .font(.footnote)
                .foregroundStyle(Color(hex: 0x3F3F46))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 12).fill(theme.soft))

            if finder.isScanning {
                VStack(spacing: 10) {
                    ProgressView(value: finder.progress).tint(theme.accent)
                    Text("Looking for similar shots… \(Int(finder.progress * 100))%")
                        .font(.footnote).foregroundStyle(Brand.muted)
                }
                .padding(.vertical, 24)
                Spacer()
            } else if finder.groups.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "checkmark.seal.fill").font(.system(size: 44)).foregroundStyle(theme.accent)
                    Text("No duplicates found").font(.system(size: 20, weight: .bold, design: .rounded))
                }
                .frame(maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(finder.groups) { group in
                            groupCard(group)
                        }
                    }
                    .padding(.bottom, 8)
                }

                Button("Move \(finder.extrasCount) extras to bin") {
                    let extras = finder.groups.flatMap(\.extras)
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    library.moveManyToBin(extras)
                    finder.removeGroups()
                }
                .buttonStyle(ChunkyButtonStyle(fill: theme.accent, edge: .black.opacity(0.4)))
            }
        }
        .padding(20)
        .background(Color(hex: 0xF6F5F2))
        .navigationTitle("Duplicates")
        .task {
            if finder.groups.isEmpty && !finder.isScanning { await finder.scan() }
        }
    }

    private func groupCard(_ group: DuplicateGroup) -> some View {
        let theme = settings.theme
        let bytes = group.extras.reduce(Int64(0)) { $0 + $1.fileSize }
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(group.assets.first?.creationDate?.formatted(date: .abbreviated, time: .shortened) ?? "Similar shots")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Text(bytes.readableSize).font(.caption.weight(.semibold)).foregroundStyle(Brand.delete)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(group.assets, id: \.localIdentifier) { asset in
                        let keep = asset.localIdentifier == group.keepID
                        Button { finder.choose(asset, in: group) } label: {
                            AssetImage(asset: asset)
                                .frame(width: 76, height: 76)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .overlay(RoundedRectangle(cornerRadius: 10)
                                    .stroke(keep ? theme.accent : Brand.line, lineWidth: keep ? 3 : 1))
                                .overlay(alignment: .bottomLeading) {
                                    Text(keep ? "Keep" : "Bin")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 5).padding(.vertical, 2)
                                        .background(RoundedRectangle(cornerRadius: 6)
                                            .fill(keep ? theme.accent : Color.black.opacity(0.7)))
                                        .padding(4)
                                }
                        }
                        .accessibilityLabel(keep ? "Kept photo" : "Goes to bin. Tap to keep this one instead")
                    }
                }
            }
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 18).fill(.white))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Brand.line, lineWidth: 2))
        .background(RoundedRectangle(cornerRadius: 18).fill(Color(hex: 0xE4E1D9)).offset(y: 4))
    }
}
