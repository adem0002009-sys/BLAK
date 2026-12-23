import SwiftUI
import UIKit

struct BLAKRootView: View {
    @StateObject private var store = BLAKStore()
    @State private var showSettings = false

    private let cols = [GridItem(.flexible(), spacing: 10),
                        GridItem(.flexible(), spacing: 10)]

    var body: some View {
        ZStack(alignment: .top) {
            background

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    header.padding(.top, 6)
                    deviceCard.padding(.top, 16)
                    sectionHead.padding(.top, 20)
                    patchGrid
                    readyBar.padding(.top, 16)
                    launchCard.padding(.top, 12)
                    cleanButton.padding(.top, 10)
                    Tracked(text: "BLAK · PATCH CONTROL CENTER · v\(PatchBridge.appVersion)",
                            size: 7.5, color: BK.dimDark, tracking: 1.7)
                        .padding(.top, 18)
                        .padding(.bottom, 26)
                }
                .padding(.horizontal, 16)
            }
        }
        .background(BK.bg.ignoresSafeArea())
        .toast(text: store.toast)
        .onAppear { store.refreshDevice() }
        .onOpenURL { store.handle($0) }
        .sheet(isPresented: $showSettings) {
            BLAKSettingsSheet(store: store)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }

    // MARK: - Background

    private var background: some View {
        ZStack {
            Image("blak-wall")
                .resizable()
                .scaledToFill()
                .overlay(
                    LinearGradient(stops: [
                        .init(color: BK.bg.opacity(0.30), location: 0.00),
                        .init(color: BK.bg.opacity(0.62), location: 0.42),
                        .init(color: BK.bg.opacity(0.90), location: 0.74),
                        .init(color: BK.bg, location: 1.00)
                    ], startPoint: .top, endPoint: .bottom)
                )
                .overlay(
                    RadialGradient(colors: [BK.cyan.opacity(0.14), .clear],
                                   center: .init(x: 0.5, y: 0.02),
                                   startRadius: 0, endRadius: 380)
                )

            Canvas { ctx, size in
                var p = Path()
                let step: CGFloat = 46
                var x: CGFloat = 0
                while x < size.width {
                    p.move(to: .init(x: x, y: 0))
                    p.addLine(to: .init(x: x, y: size.height))
                    x += step
                }
                var y: CGFloat = 0
                while y < size.height {
                    p.move(to: .init(x: 0, y: y))
                    p.addLine(to: .init(x: size.width, y: y))
                    y += step
                }
                ctx.stroke(p, with: .color(BK.cyan.opacity(0.065)), lineWidth: 1)
            }
            .mask(LinearGradient(colors: [.black, .black.opacity(0.35), .clear],
                                 startPoint: .top, endPoint: .bottom))
        }
        .ignoresSafeArea()
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 11) {
            Image("blak-wall")
                .resizable()
                .scaledToFill()
                .frame(width: 42, height: 42)
                .clipShape(Circle())
                .overlay(Circle().stroke(BK.cyan.opacity(0.85), lineWidth: 1.5))
                .shadow(color: BK.cyan.opacity(0.55), radius: 8)

            VStack(alignment: .leading, spacing: 4) {
                Text("BLAK")
                    .font(.system(size: 21, weight: .heavy))
                    .tracking(1.4)
                    .foregroundColor(BK.ink)
                Tracked(text: "PATCH CONTROL CENTER", size: 8.2, color: BK.cyan, tracking: 2.4)
            }
            Spacer()

            Button {
                showSettings = true
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(BK.cyan)
                    .frame(width: 42, height: 42)
                    .background(
                        Circle().fill(RadialGradient(colors: [BK.cyan.opacity(0.18), BK.cardBot],
                                                     center: .init(x: 0.5, y: 0.3),
                                                     startRadius: 2, endRadius: 40))
                    )
                    .overlay(Circle().stroke(BK.cyan.opacity(0.30), lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Device status

    private var deviceCard: some View {
        VStack(spacing: 0) {
            HStack(spacing: 7) {
                Image(systemName: "info.circle")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(BK.cyan)
                Tracked(text: "DEVICE STATUS", size: 10.5, color: BK.cyan, tracking: 2.1)
            }
            .padding(.bottom, 9)

            Rectangle()
                .fill(LinearGradient(colors: [.clear, BK.cyan.opacity(0.32), .clear],
                                     startPoint: .leading, endPoint: .trailing))
                .frame(height: 1)

            row(icon: "iphone", title: "iOS", value: store.device.systemVersion, color: BK.ink)
            row(icon: "cpu", title: "Device", value: store.device.prettyName, color: BK.ink)
            row(icon: "checkmark.shield.fill",
                title: "Support",
                value: store.device.isSupported ? "SUPPORTED" : "NOT SUPPORTED",
                color: store.device.isSupported ? BK.green : BK.red)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(BK.cardFill))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(BK.cardStroke, lineWidth: 1)
        )
        .overlay(alignment: .top) {
            Rectangle()
                .fill(LinearGradient(colors: [.clear, BK.cyan.opacity(0.5), .clear],
                                     startPoint: .leading, endPoint: .trailing))
                .frame(height: 1)
        }
    }

    private func row(icon: String, title: String, value: String, color: Color) -> some View {
        HStack {
            HStack(spacing: 9) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(BK.cyan)
                    .frame(width: 18)
                Text(title)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(BK.ink.opacity(0.82))
            }
            Spacer(minLength: 8)
            Text(value)
                .font(.system(size: 13, weight: .heavy))
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.65)
                .shadow(color: color.opacity(0.35), radius: 8)
        }
        .padding(.vertical, 8)
        .overlay(alignment: .top) {
            Rectangle().fill(Color.white.opacity(0.045)).frame(height: 1)
        }
    }

    // MARK: - Section head

    private var sectionHead: some View {
        HStack {
            HStack(spacing: 8) {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 12, weight: .heavy))
                    .foregroundColor(BK.cyan)
                    .shadow(color: BK.cyan.opacity(0.8), radius: 6)
                Tracked(text: "PATCH OPTIONS", size: 12.5, color: BK.ink, tracking: 2.0)
            }
            Spacer()
            Tracked(text: "SELECT TO ENABLE", size: 7.5, color: BK.dim.opacity(0.85), tracking: 1.6)
        }
        .padding(.horizontal, 2)
        .padding(.bottom, 10)
    }

    // MARK: - Patch grid

    private var patchGrid: some View {
        LazyVGrid(columns: cols, spacing: 10) {
            ForEach(store.patches) { patch in
                BLAKPatchCard(patch: patch) { store.toggle(patch) }
            }
        }
    }

    // MARK: - Ready bar

    private var readyBar: some View {
        HStack(spacing: 7) {
            Circle()
                .fill(store.armedCount > 0 ? BK.green : BK.cyan)
                .frame(width: 6, height: 6)
                .shadow(color: store.armedCount > 0 ? BK.green : BK.cyan, radius: 5)
            Text(readyText)
                .font(.system(size: 8.4, weight: .heavy))
                .tracking(1.5)
                .foregroundColor(store.armedCount > 0 ? BK.green.opacity(0.85) : BK.dim)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }

    private var readyText: String {
        let n = store.armedCount
        if n == 0 { return "READY — ACTIVATE PATCHES MANUALLY" }
        return "\(n) PATCH\(n == 1 ? "" : "ES") ARMED — PRESS LAUNCH"
    }

    // MARK: - Launch

    private var launchCard: some View {
        VStack(spacing: 10) {
            HStack(spacing: 7) {
                Circle().fill(BK.cyan).frame(width: 6, height: 6)
                    .shadow(color: BK.cyan, radius: 5)
                Tracked(text: "LAUNCH GAME", size: 8.6, color: BK.ink.opacity(0.8), tracking: 1.6)
                Spacer()
                Tracked(text: "\(store.armedCount) ARMED", size: 7.6, color: BK.dim, tracking: 1.2)
            }
            HStack(spacing: 9) {
                launchButton(title: "FF NORMAL", subtitle: "FREE FIRE", isRed: true) {
                    openGame(variants: GameLauncher.normal, label: "FF NORMAL")
                }
                launchButton(title: "FF MAX", subtitle: "FREE FIRE MAX", isRed: false) {
                    openGame(variants: GameLauncher.max, label: "FF MAX")
                }
            }
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(BK.cardFill))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(BK.cardStroke, lineWidth: 1))
    }

    private func launchButton(title: String,
                              subtitle: String,
                              isRed: Bool,
                              action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Text(title)
                    .font(.system(size: 12.5, weight: .heavy))
                    .tracking(0.6)
                    .foregroundColor(isRed ? .white : BK.ink)
                Tracked(text: subtitle,
                        size: 7.2,
                        color: isRed ? Color.white.opacity(0.75) : BK.dim,
                        tracking: 1.0)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 11)
            .background(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(isRed
                          ? LinearGradient(colors: [BK.red, Color(red: 0.75, green: 0.07, blue: 0.12)],
                                           startPoint: .top, endPoint: .bottom)
                          : LinearGradient(colors: [BK.cardTop, BK.cardBot],
                                           startPoint: .top, endPoint: .bottom))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .stroke(isRed ? Color.white.opacity(0.18) : BK.cyan.opacity(0.30), lineWidth: 1)
            )
            .shadow(color: isRed ? BK.red.opacity(0.45) : .clear, radius: 12, y: 6)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Clean

    private var cleanButton: some View {
        Button {
            store.cleanCache()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "trash.slash.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(BK.cyan)
                Text("Clean Cache & Temp")
                    .font(.system(size: 12.5, weight: .heavy))
                    .tracking(0.4)
                    .foregroundColor(BK.ink.opacity(0.85))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(BK.cardFill))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(BK.cyan.opacity(0.20), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Actions

    private func openGame(variants: [String], label: String) {
        let n = store.armedCount
        store.show(n > 0 ? "\(label) · LOADING \(n) PATCH\(n == 1 ? "" : "ES")"
                         : "\(label) · LAUNCHING")

        // نكتبو البروفايل باش يلقاه المحرّك
        PatchBridge.writeToDocuments(patches: store.patches, device: store.device)

        GameLauncher.open(variants) { ok in
            if !ok {
                store.show("Free Fire not installed · opening App Store")
                GameLauncher.openStore()
            }
        }
    }
}
