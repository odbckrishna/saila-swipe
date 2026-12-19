import Photos
import SwiftUI

/// Reads the photo library and keeps the swipe queue and the delete bin.
/// Nothing is uploaded: all work happens on the iPhone.
@MainActor
final class PhotoLibrary: ObservableObject {
    @Published private(set) var authorization: PHAuthorizationStatus = .notDetermined
    @Published private(set) var queue: [PHAsset] = []
    @Published private(set) var bin: [PHAsset] = []
    @Published private(set) var reviewedCount = 0
    @Published private(set) var lastFreedBytes: Int64 = 0

    /// Asset ids already decided (kept or binned) so they are not shown again.
    @AppStorage("reviewedIDs") private var reviewedStore: String = ""
    @AppStorage("binIDs") private var binStore: String = ""

    private var history: [(asset: PHAsset, binned: Bool)] = []
    let imageManager = PHCachingImageManager()

    var binBytes: Int64 { bin.reduce(0) { $0 + $1.fileSize } }

    func requestAccessAndLoad() async {
        authorization = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        guard authorization == .authorized || authorization == .limited else { return }
        load()
    }

    func load() {
        let reviewed = Set(reviewedStore.split(separator: ",").map(String.init))
        let binIDs = binStore.split(separator: ",").map(String.init)

        let options = PHFetchOptions()
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        let result = PHAsset.fetchAssets(with: options)
        var items: [PHAsset] = []
        result.enumerateObjects { asset, _, _ in
            if !reviewed.contains(asset.localIdentifier) { items.append(asset) }
        }
        queue = items

        let binResult = PHAsset.fetchAssets(withLocalIdentifiers: binIDs, options: nil)
        var binned: [PHAsset] = []
        binResult.enumerateObjects { asset, _, _ in binned.append(asset) }
        bin = binned
        reviewedCount = reviewed.count
    }

    /// Swipe right: keep.
    func keep(_ asset: PHAsset) { decide(asset, binned: false) }

    /// Swipe left: move to the in-app delete bin (not deleted yet).
    func moveToBin(_ asset: PHAsset) { decide(asset, binned: true) }

    private func decide(_ asset: PHAsset, binned: Bool) {
        queue.removeAll { $0.localIdentifier == asset.localIdentifier }
        if binned { bin.append(asset) }
        history.append((asset, binned))
        reviewedCount += 1
        persist()
    }

    /// Sends several photos to the bin at once (used by the duplicates screen).
    func moveManyToBin(_ assets: [PHAsset]) {
        var inBin = Set(bin.map(\.localIdentifier))
        for asset in assets where !inBin.contains(asset.localIdentifier) {
            queue.removeAll { $0.localIdentifier == asset.localIdentifier }
            bin.append(asset)
            history.append((asset, true))
            inBin.insert(asset.localIdentifier)
            reviewedCount += 1
        }
        persist()
    }

    var canUndo: Bool { !history.isEmpty }

    func undo() {
        guard let last = history.popLast() else { return }
        if last.binned { bin.removeAll { $0.localIdentifier == last.asset.localIdentifier } }
        queue.insert(last.asset, at: 0)
        reviewedCount = max(0, reviewedCount - 1)
        persist()
    }

    /// Number of deletes in a row, for the combo counter.
    var combo: Int {
        var n = 0
        for step in history.reversed() { if step.binned { n += 1 } else { break } }
        return n
    }

    func rescue(_ asset: PHAsset) {
        bin.removeAll { $0.localIdentifier == asset.localIdentifier }
        queue.insert(asset, at: 0)
        persist()
    }

    func rescueAll() {
        queue.insert(contentsOf: bin, at: 0)
        bin.removeAll()
        persist()
    }

    /// Deletes everything in the bin from the Photos library in one go.
    /// iOS shows its own confirmation, and the items stay in
    /// "Recently Deleted" for 30 days.
    func deleteBin() async throws -> Int {
        let toDelete = bin
        guard !toDelete.isEmpty else { return 0 }
        let bytes = binBytes
        try await PHPhotoLibrary.shared().performChanges {
            PHAssetChangeRequest.deleteAssets(toDelete as NSArray)
        }
        lastFreedBytes = bytes
        bin.removeAll()
        persist()
        return toDelete.count
    }

    private func persist() {
        let decided = Set(reviewedStore.split(separator: ",").map(String.init))
            .union(history.map { $0.asset.localIdentifier })
            .subtracting(queue.map(\.localIdentifier))
        reviewedStore = decided.joined(separator: ",")
        binStore = bin.map(\.localIdentifier).joined(separator: ",")
    }
}

extension PHAsset {
    /// File size in bytes, read from the asset's resources.
    var fileSize: Int64 {
        PHAssetResource.assetResources(for: self)
            .compactMap { $0.value(forKey: "fileSize") as? Int64 }
            .first ?? 0
    }
}

extension Int64 {
    var readableSize: String {
        ByteCountFormatter.string(fromByteCount: self, countStyle: .file)
    }
}
