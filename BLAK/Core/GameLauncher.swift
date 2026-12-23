import Foundation
import UIKit

/// بلاي-لودر اللعبة: كيجرّب كل السكيمات المعروفة حتى واحد يخدم
enum GameLauncher {
    static let normal: [String] = ["freefire://", "freefireth://", "com.dts.freefireth://"]
    static let max:    [String] = ["freefiremax://", "freefire://", "com.dts.freefiremax://"]
    static let store:  String   = "itms-apps://itunes.apple.com/app/id989673964"

    /// كيرجع true إلا تحلّات اللعبة
    static func open(_ variants: [String], completion: @escaping (Bool) -> Void) {
        attempt(variants, index: 0, completion: completion)
    }

    private static func attempt(_ list: [String],
                                index: Int,
                                completion: @escaping (Bool) -> Void) {
        guard index < list.count else {
            completion(false)
            return
        }
        guard let url = URL(string: list[index]) else {
            attempt(list, index: index + 1, completion: completion)
            return
        }
        UIApplication.shared.open(url, options: [:]) { ok in
            if ok {
                completion(true)
            } else {
                attempt(list, index: index + 1, completion: completion)
            }
        }
    }

    static func openStore() {
        guard let url = URL(string: store) else { return }
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
    }
}
