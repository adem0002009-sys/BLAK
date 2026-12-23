import SwiftUI

/// كارطة باتش واحدة (Aim Drag / Antenna / 144 FPS ...)
struct BLAKPatchCard: View {
    let patch: BLAKPatch
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 12, weight: .heavy))
                        .foregroundColor(patch.isOn ? BK.green : BK.cyan)
                        .shadow(color: (patch.isOn ? BK.green : BK.cyan).opacity(0.8), radius: 6)
                    Spacer()
                    Text(patch.isOn ? "ON" : "OFF")
                        .font(.system(size: 7.6, weight: .black))
                        .tracking(1.0)
                        .foregroundColor(patch.isOn ? Color(red: 0.02, green: 0.08, blue: 0.05) : BK.dim)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(patch.isOn ? BK.green : Color.white.opacity(0.05)))
                }

                Text(patch.name)
                    .font(.system(size: 16, weight: .heavy))
                    .foregroundColor(BK.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.top, 9)

                Tracked(text: patch.game,
                        size: 7.4,
                        color: patch.isOn ? BK.green.opacity(0.85) : BK.cyan,
                        tracking: 0.9)
                    .padding(.top, 5)

                HStack(spacing: 6) {
                    ZStack {
                        Circle()
                            .stroke(patch.isOn ? BK.green : BK.dim.opacity(0.6), lineWidth: 1.4)
                            .frame(width: 11, height: 11)
                        if patch.isOn {
                            Circle()
                                .fill(BK.green)
                                .frame(width: 11, height: 11)
                                .shadow(color: BK.green.opacity(0.9), radius: 5)
                            Image(systemName: "checkmark")
                                .font(.system(size: 6, weight: .black))
                                .foregroundColor(Color(red: 0.02, green: 0.08, blue: 0.05))
                        }
                    }
                    Tracked(text: patch.isOn ? "PATCH ACTIVE" : "ACTIVATE PATCH",
                            size: 7.2,
                            color: patch.isOn ? BK.green.opacity(0.9) : BK.dim.opacity(0.9),
                            tracking: 0.8)
                }
                .padding(.top, 9)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .top) {
                    Rectangle().fill(Color.white.opacity(0.06)).frame(height: 1)
                }
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 11)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .fill(patch.isOn ? BK.activeFill : BK.cardFill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .stroke(patch.isOn ? BK.activeStroke : BK.cyan.opacity(0.16), lineWidth: 1)
            )
            .shadow(color: patch.isOn ? BK.green.opacity(0.28) : .clear, radius: 14)
        }
        .buttonStyle(.plain)
    }
}
