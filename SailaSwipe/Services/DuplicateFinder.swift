import Photos
import SwiftUI
import Vision

/// A set of near-identical photos taken close together. One stays (`keepID`),
/// the others are "extras" that can go to the delete bin.
struct DuplicateGroup: Identifiable {
    let id = UUID()
    var assets: [PHAsset]
    var keepID: String

    var extras: [PHAsset] { assets.filter { $0.localIdentifier != keepID } }
}

/// Finds similar shots on the iPhone using Apple's Vision framework.
/// Photos are compared on the phone only; nothing is uploaded.
@MainActor
final class DuplicateFinder: ObservableObject {
    @Published private(set) var groups: [DuplicateGroup] = []
    @Published private(set) var isScanning = false
    @Published private(set) var progress: Double = 0

    /// How alike two photos must be (lower = stricter). Tune after testing.
    nonisolated static let similarityThreshold: Float = 0.45
    /// Photos further apart in time than this are never grouped.
    nonisolated static let maxGapSeconds: TimeInterval = 120

    var extrasCount: Int { groups.reduce(0) { $0 + $1.extras.count } }

    func scan(limit: Int = 1500) async {
        guard !isScanning else { return }
        isScanning = true
        progress = 0
        let found = await Task.detached(priority: .userInitiated) {
            Self.findGroups(limit: limit) { value in
                Task { @MainActor in self.progress = value }
            }
        }.value
        groups = found.map { DuplicateGroup(assets: $0, keepID: Self.bestShot(in: $0).localIdentifier) }
        progress = 1
        isScanning = false
    }

    func choose(_ asset: PHAsset, in group: DuplicateGroup) {
        guard let i = groups.firstIndex(where: { $0.id == group.id }) else { return }
        groups[i].keepID = asset.localIdentifier
    }

    func removeGroups() { groups.removeAll() }

    /// Highest resolution wins; a favourite always wins.
    nonisolated static func bestShot(in assets: [PHAsset]) -> PHAsset {
        assets.max { a, b in
            if a.isFavorite != b.isFavorite { return b.isFavorite }
            return a.pixelWidth * a.pixelHeight < b.pixelWidth * b.pixelHeight
        } ?? assets[0]
    }

    nonisolated static func findGroups(limit: Int, progress: @escaping @Sendable (Double) -> Void) -> [[PHAsset]] {
        let options = PHFetchOptions()
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        options.fetchLimit = limit
        let result = PHAsset.fetchAssets(with: .image, options: options)
        var assets: [PHAsset] = []
        result.enumerateObjects { asset, _, _ in assets.append(asset) }

        var groups: [[PHAsset]] = []
        var current: [PHAsset] = []
        var lastPrint: VNFeaturePrintObservation?
        var lastDate: Date?

        for (index, asset) in assets.enumerated() {
            let print = featurePrint(for: asset)
            var similar = false
            if let date = asset.creationDate, let previous = lastDate,
               abs(previous.timeIntervalSince(date)) < maxGapSeconds,
               let print, let lastPrint {
                var distance: Float = 0
                if (try? lastPrint.computeDistance(&distance, to: print)) != nil,
                   distance < similarityThreshold {
                    similar = true
                }
            }
            if similar {
                current.append(asset)
            } else {
                if current.count > 1 { groups.append(current) }
                current = [asset]
            }
            lastPrint = print
            lastDate = asset.creationDate
            if index % 20 == 0 { progress(Double(index) / Double(max(assets.count, 1))) }
        }
        if current.count > 1 { groups.append(current) }
        return groups
    }

    nonisolated static func featurePrint(for asset: PHAsset) -> VNFeaturePrintObservation? {
        let options = PHImageRequestOptions()
        options.isSynchronous = true
        options.deliveryMode = .fastFormat
        options.resizeMode = .fast
        options.isNetworkAccessAllowed = false

        var cgImage: CGImage?
        PHImageManager.default().requestImage(for: asset,
                                              targetSize: CGSize(width: 300, height: 300),
                                              contentMode: .aspectFit,
                                              options: options) { image, _ in
            cgImage = image?.cgImage
        }
        guard let cgImage else { return nil }

        let request = VNGenerateImageFeaturePrintRequest()
        try? VNImageRequestHandler(cgImage: cgImage, options: [:]).perform([request])
        return request.results?.first
    }
}
