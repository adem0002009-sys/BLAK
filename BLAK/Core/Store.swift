import Foundation
import SwiftUI
import UIKit

final class BLAKStore: ObservableObject {
    @Published var patches: [BLAKPatch]
    @Published var device: BLAKDevice
    @Published var toast: String?
    @Published var haptics: Bool {
        didSet { UserDefaults.standard.set(haptics, forKey: Self.hapticsKey) }
    }

    private static let patchesKey = "blak.v379.patches"
    private static let hapticsKey = "blak.v379.haptics"

    init() {
        let savedHaptics = UserDefaults.standard.object(forKey: Self.hapticsKey) as? Bool
        haptics = savedHaptics ?? true
        device = BLAKDevice.current()
        patches = BLAKPatch.defaults
        load()
    }

    // MARK: - State

    var armedCount: Int { patches.filter { $0.isOn }.count }

    func refreshDevice() {
        device = BLAKDevice.current()
    }

    func toggle(_ patch: BLAKPatch) {
        guard let idx = patches.firstIndex(where: { $0.id == patch.id }) else { return }
        patches[idx].isOn.toggle()
        let on = patches[idx].isOn

        if haptics {
            UIImpactFeedbackGenerator(style: on ? .medium : .light).impactOccurred()
        }

        persist()
        PatchBridge.writeToDocuments(patches: patches, device: device)

        BLAKPatchApplier.shared.set(patch: patches[idx], enabled: on) { [weak self] result in
            guard let self = self else { return }
            if case .failure(let err) = result {
                self.show("\(patch.name) · \(err.localizedDescription)")
            }
        }
        show(on ? "\(patch.name) · ARMED" : "\(patch.name) · DISABLED")
    }

    func resetAll() {
        for i in patches.indices { patches[i].isOn = false }
        persist()
        PatchBridge.writeToDocuments(patches: patches, device: device)
        BLAKPatchApplier.shared.revertAll()
        show("All patches reset")
    }

    func cleanCache() {
        let fm = FileManager.default
        let tmp = fm.temporaryDirectory
        let files = (try? fm.contentsOfDirectory(at: tmp,
                                                 includingPropertiesForKeys: [.fileSizeKey])) ?? []
        var freed = 0
        for f in files {
            let size = (try? f.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
            if (try? fm.removeItem(at: f)) != nil { freed += size }
        }
        resetAll()
        show("Cache cleared · \(ByteCountFormatter.string(fromByteCount: Int64(freed), countStyle: .file))")
    }

    // MARK: - Profile (ملف الاختيار للمحرّك)

    func profileJSON() -> String {
        PatchBridge.json(patches: patches, device: device)
    }

    func profileBase64() -> String {
        PatchBridge.compactBase64(patches: patches, device: device)
    }

    func copyProfile() {
        UIPasteboard.general.string = profileJSON()
        show("Patch profile copied")
    }

    func saveProfile() {
        if PatchBridge.writeToDocuments(patches: patches, device: device) != nil {
            show("Saved · Documents/patches.json")
        } else {
            show("Could not write profile")
        }
    }

    // MARK: - blak:// deep link

    func handle(_ url: URL) {
        guard let ids = PatchBridge.parse(url) else { return }
        for i in patches.indices {
            patches[i].isOn = ids.contains(patches[i].id)
        }
        persist()
        PatchBridge.writeToDocuments(patches: patches, device: device)
        show("Profile loaded from link · \(armedCount) armed")
    }

    // MARK: - Toast

    func show(_ text: String) {
        withAnimation(.easeOut(duration: 0.2)) { toast = text }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.7) { [weak self] in
            guard let self = self else { return }
            withAnimation(.easeIn(duration: 0.25)) { self.toast = nil }
        }
    }

    // MARK: - Persistence

    private func persist() {
        if let data = try? JSONEncoder().encode(patches) {
            UserDefaults.standard.set(data, forKey: Self.patchesKey)
        }
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: Self.patchesKey),
           let saved = try? JSONDecoder().decode([BLAKPatch].self, from: data),
           !saved.isEmpty {
            // نحافظو على أي باتش جديد زدنا فالكود من بعد
            var merged = saved
            for def in BLAKPatch.defaults where !merged.contains(where: { $0.id == def.id }) {
                merged.append(def)
            }
            patches = merged
        }
    }
}

// MARK: - جسر المحرّك

/// الواجهة كتخدم بوحدها بلا محرّك. أول ما تربط المحرّك هنا، كيولّي التفعيل حقيقي.
final class BLAKPatchApplier {
    static let shared = BLAKPatchApplier()

    enum Outcome { case success, failure(Error) }

    /// مثال:
    /// BLAKPatchApplier.shared.applying = { patch, enabled, done in
    ///     PatchTransaction.shared.set(module: patch.id, enabled: enabled) { err in
    ///         done(err.map { .failure($0) } ?? .success)
    ///     }
    /// }
    var applying: ((BLAKPatch, Bool, @escaping (Outcome) -> Void) -> Void)?
    var reverting: (() -> Void)?

    func set(patch: BLAKPatch, enabled: Bool, completion: @escaping (Outcome) -> Void) {
        guard let applying = applying else {
            completion(.success)
            return
        }
        applying(patch, enabled, completion)
    }

    func revertAll() {
        reverting?()
    }
}
