import SwiftUI

/// ألوان وأحجام الواجهة
enum BK {
    static let bg       = Color(red: 0.016, green: 0.031, blue: 0.043)   // #04080b
    static let cardTop  = Color(red: 0.039, green: 0.086, blue: 0.114)
    static let cardBot  = Color(red: 0.020, green: 0.047, blue: 0.063)
    static let cyan     = Color(red: 0.184, green: 0.863, blue: 1.000)   // #2fdcff
    static let green    = Color(red: 0.243, green: 0.878, blue: 0.541)   // #3ee08a
    static let red      = Color(red: 1.000, green: 0.231, blue: 0.302)
    static let ink      = Color(red: 0.918, green: 0.965, blue: 0.984)
    static let dim      = Color(red: 0.478, green: 0.604, blue: 0.651)
    static let dimDark  = Color(red: 0.302, green: 0.380, blue: 0.420)

    static var cardFill: LinearGradient {
        LinearGradient(colors: [cardTop.opacity(0.92), cardBot.opacity(0.90)],
                       startPoint: .top, endPoint: .bottom)
    }

    static var cardStroke: Color { cyan.opacity(0.22) }

    static var activeFill: LinearGradient {
        LinearGradient(colors: [Color(red: 0.047, green: 0.133, blue: 0.110),
                                Color(red: 0.020, green: 0.055, blue: 0.055)],
                       startPoint: .top, endPoint: .bottom)
    }

    static var activeStroke: Color { green.opacity(0.45) }
}

/// نص صغير بحروف متباعدة (شكل الشاشات التقنية)
struct Tracked: View {
    let text: String
    var size: CGFloat = 8
    var weight: Font.Weight = .heavy
    var color: Color = BK.dim
    var tracking: CGFloat = 1.6

    var body: some View {
        Text(text)
            .font(.system(size: size, weight: weight))
            .tracking(tracking)
            .foregroundColor(color)
    }
}
