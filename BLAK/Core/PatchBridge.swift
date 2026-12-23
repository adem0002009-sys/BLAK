import Foundation

/// جسر بين الواجهة وملف الباتشات اللي كيقراه المحرّك (3105 / dylib).
/// التطبيق بوحدو ما كيقدرش يمسّ ذاكرة تطبيق آخر فـ iOS —
/// اللي كيطبّق فعلاً هو المحرّك، وهذا الملف كيوصّل ليه الاختيار.
enum PatchBridge {

    struct Profile: Codable {
        var app: String
        var version: String
        var build: String
        var device: String
        var ios: String
        var stamp: String
        var active: [String]
    }

    static var appVersion: String {
        (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String) ?? "3.7.9"
    }

    static var buildNumber: String {
        (Bundle.main.infoDictionary?["CFBundleVersion"] as? String) ?? "1"
    }

    static func makeProfile(patches: [BLAKPatch], device: BLAKDevice) -> Profile {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
        f.locale = Locale(identifier: "en_US_POSIX")
        return Profile(app: "BLAK",
                       version: appVersion,
                       build: buildNumber,
                       device: device.machineID,
                       ios: device.systemVersion,
                       stamp: f.string(from: Date()),
                       active: patches.filter { $0.isOn }.map { $0.id })
    }

    static func json(patches: [BLAKPatch], device: BLAKDevice) -> String {
        let p = makeProfile(patches: patches, device: device)
        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? enc.encode(p),
              let s = String(data: data, encoding: .utf8) else { return "{}" }
        return s
    }

    static func compactBase64(patches: [BLAKPatch], device: BLAKDevice) -> String {
        let p = makeProfile(patches: patches, device: device)
        let enc = JSONEncoder()
        guard let data = try? enc.encode(p) else { return "" }
        return data.base64EncodedString()
    }

    /// كيكتب patches.json فـ Documents (يتقرا بـ Filza / iMazing / أي أداة ملفات)
    @discardableResult
    static func writeToDocuments(patches: [BLAKPatch], device: BLAKDevice) -> URL? {
        let fm = FileManager.default
        guard let dir = fm.urls(for: .documentDirectory, in: .userDomainMask).first else { return nil }
        let url = dir.appendingPathComponent("patches.json")
        do {
            try json(patches: patches, device: device).write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }

    /// blak://apply?p=<base64>  →  كيرجّع الـ id اللي كانو مفعّلين
    static func parse(_ url: URL) -> [String]? {
        guard url.scheme?.lowercased() == "blak" else { return nil }
        guard let comps = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let raw = comps.queryItems?.first(where: { $0.name == "p" })?.value,
              let data = Data(base64Encoded: raw) else { return nil }
        struct Tiny: Codable { var active: [String] }
        return (try? JSONDecoder().decode(Tiny.self, from: data))?.active
    }
}
