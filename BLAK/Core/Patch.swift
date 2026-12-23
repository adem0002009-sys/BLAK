import Foundation

/// باتش واحد داخل الشبكة
struct BLAKPatch: Identifiable, Codable, Equatable {
    var id: String
    var name: String
    var game: String
    var bundleID: String
    var isOn: Bool = false
}

extension BLAKPatch {
    static let ffGame   = "FREE FIRE • NORMAL"
    static let ffBundle = "com.dts.freefireth"

    /// الباتشات الافتراضية — بدّل/زيد من هنا
    static let defaults: [BLAKPatch] = [
        .init(id: "aimdrag", name: "Aim Drag",    game: ffGame, bundleID: ffBundle),
        .init(id: "aimneck", name: "Aim Neck",    game: ffGame, bundleID: ffBundle),
        .init(id: "antenna", name: "Antenna",     game: ffGame, bundleID: ffBundle),
        .init(id: "fps144",  name: "144 FPS",     game: ffGame, bundleID: ffBundle),
        .init(id: "aimbody", name: "Aim Body",    game: ffGame, bundleID: ffBundle),
        .init(id: "modskin", name: "Mod Skin",    game: ffGame, bundleID: ffBundle),
        .init(id: "magic",   name: "Magic",       game: ffGame, bundleID: ffBundle),
        .init(id: "sens",    name: "Sensitivity", game: ffGame, bundleID: ffBundle)
    ]
}
