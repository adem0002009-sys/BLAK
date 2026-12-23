import SwiftUI

extension View {
    /// شريط رسالة قصير أسفل الشاشة
    func toast(text: String?) -> some View {
        overlay(alignment: .bottom) {
            if let text = text {
                Text(text)
                    .font(.system(size: 11.5, weight: .bold))
                    .tracking(0.4)
                    .foregroundColor(BK.ink)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                            .fill(BK.cardTop.opacity(0.98))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                            .stroke(BK.cyan.opacity(0.35), lineWidth: 1)
                    )
                    .shadow(color: BK.cyan.opacity(0.25), radius: 16)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 26)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }
}
