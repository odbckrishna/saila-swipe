import Photos
import SwiftUI

/// Everything swiped left waits here. Tap a thumbnail to rescue it,
/// or delete them all from the Photos library with one tap.
struct BinView: View {
    @EnvironmentObject private var library: PhotoLibrary
    @EnvironmentObject private var settings: AppSettings
    @State private var deletedCount: Int?
    @State private var errorText: String?

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 4)

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                VStack(alignment: .leading) {
                    Text("\(library.bin.count) items").font(.system(size: 22, weight: .bold, design: .rounded))
                    Text("Tap a thumbnail to rescue it").font(.caption).foregroundStyle(Brand.muted)
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text(library.binBytes.readableSize).font(.system(size: 22, weight: .bold, design: .rounded)).foregroundStyle(Brand.delete)
                    Text("will be freed").font(.caption).foregroundStyle(Brand.muted)
                }
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 18).fill(.white))
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(Brand.line, lineWidth: 2))

            ScrollView {
                LazyVGrid(columns: columns, spacing: 6) {
                    ForEach(library.bin, id: \.localIdentifier) { asset in
                        Button { library.rescue(asset) } label: {
                            AssetImage(asset: asset)
                                .aspectRatio(1, contentMode: .fit)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(.white, lineWidth: 3))
                        }
                        .accessibilityLabel("Rescue this item")
                    }
                }
            }

            Text("Deleted items go to Recently Deleted in Photos, where iOS keeps them for 30 days.")
                .font(.caption).foregroundStyle(Brand.muted)

            HStack(spacing: 10) {
                Button("Rescue all") { library.rescueAll() }
                    .buttonStyle(ChunkyButtonStyle(fill: .white, edge: Color(hex: 0xE4E1D9), foreground: Brand.ink))
                Button(library.bin.isEmpty ? "Nothing to delete" : "Delete \(library.bin.count) items") {
                    Task {
                        do { deletedCount = try await library.deleteBin() }
                        catch { errorText = "Nothing was deleted." }
                    }
                }
                .buttonStyle(ChunkyButtonStyle(fill: Brand.delete, edge: Brand.deleteEdge))
                .disabled(library.bin.isEmpty)
                .layoutPriority(1)
            }
            if let errorText { Text(errorText).font(.caption).foregroundStyle(Brand.delete) }
        }
        .padding(20)
        .background(Color(hex: 0xF6F5F2))
        .navigationTitle("Delete bin")
        .navigationDestination(item: $deletedCount) { count in
            DoneView(count: count, freed: library.lastFreedBytes)
        }
    }
}
