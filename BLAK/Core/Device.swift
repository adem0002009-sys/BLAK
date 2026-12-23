import Foundation
import UIKit

/// كشف الجهاز ونسخة iOS الحقيقية (بلا قيم ثابتة)
struct BLAKDevice {
    let systemVersion: String
    let machineID: String
    let prettyName: String
    let isSupported: Bool

    private static let names: [String: String] = [
        "iPhone10,3": "iPhone X",      "iPhone10,6": "iPhone X",
        "iPhone11,2": "iPhone XS",     "iPhone11,4": "XS Max",
        "iPhone11,6": "XS Max",        "iPhone11,8": "iPhone XR",
        "iPhone12,1": "iPhone 11",     "iPhone12,3": "11 Pro",
        "iPhone12,5": "11 Pro Max",    "iPhone12,8": "iPhone SE 2",
        "iPhone13,1": "12 mini",       "iPhone13,2": "iPhone 12",
        "iPhone13,3": "12 Pro",        "iPhone13,4": "12 Pro Max",
        "iPhone14,2": "13 Pro",        "iPhone14,3": "13 Pro Max",
        "iPhone14,4": "13 mini",       "iPhone14,5": "iPhone 13",
        "iPhone14,6": "SE 3",          "iPhone14,7": "iPhone 14",
        "iPhone14,8": "14 Plus",       "iPhone15,2": "14 Pro",
        "iPhone15,3": "14 Pro Max",    "iPhone15,4": "iPhone 15",
        "iPhone15,5": "15 Plus",       "iPhone16,1": "15 Pro",
        "iPhone16,2": "15 Pro Max",    "iPhone17,1": "16 Pro",
        "iPhone17,2": "16 Pro Max",    "iPhone17,3": "iPhone 16",
        "iPhone17,4": "16 Plus",       "iPhone18,1": "17 Pro",
        "iPhone18,2": "17 Pro Max",    "iPhone18,3": "iPhone 17",
        "iPhone18,4": "iPhone 17 Air",
        "iPad13,4": "iPad Pro 11",     "iPad13,8": "iPad Pro 12.9",
        "iPad14,1": "iPad mini 6",     "iPad16,3": "iPad Pro M4 11"
    ]

    static func machine() -> String {
        var info = utsname()
        uname(&info)
        let mirror = Mirror(reflecting: info.machine)
        let id = mirror.children.reduce(into: "") { result, element in
            if let value = element.value as? Int8, value != 0 {
                result.append(Character(UnicodeScalar(UInt8(value))))
            }
        }
        return id.isEmpty ? "iPhone" : id
    }

    static func current() -> BLAKDevice {
        let v = UIDevice.current.systemVersion
        let m = machine()
        let pretty = names[m] ?? (m.hasPrefix("iPad") ? "iPad" : "iPhone")
        let major = Int(v.split(separator: ".").first ?? "0") ?? 0
        return BLAKDevice(systemVersion: v,
                          machineID: m,
                          prettyName: "\(pretty) · \(m)",
                          isSupported: major >= 15)
    }
}
