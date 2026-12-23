import SwiftUI
import UIKit

struct BLAKSettingsSheet: View {
    @ObservedObject var store: BLAKStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Toggle("Haptics", isOn: $store.haptics)
                        .tint(BK.green)
                } header: {
                    Tracked(text: "FEEDBACK", size: 9, color: BK.dim, tracking: 1.4)
                }

                Section {
                    infoRow("Device", store.device.prettyName)
                    infoRow("iOS", store.device.systemVersion)
                    infoRow("Armed", "\(store.armedCount)")
                } header: {
                    Tracked(text: "DEVICE", size: 9, color: BK.dim, tracking: 1.4)
                }

                Section {
                    Button {
                        store.copyProfile()
                    } label: {
                        Label("Copy patch profile", systemImage: "doc.on.doc")
                    }

                    ShareLink(item: store.profileJSON()) {
                        Label("Share profile", systemImage: "square.and.arrow.up")
                    }

                    Button {
                        store.saveProfile()
                    } label: {
                        Label("Save patches.json", systemImage: "externaldrive")
                    }
                } header: {
                    Tracked(text: "PROFILE", size: 9, color: BK.dim, tracking: 1.4)
                } footer: {
                    Text("الملف كيفيه المحرّك (3105 / dylib) باش يعرف شنو مفعّل.")
                        .font(.system(size: 11))
                }

                Section {
                    Button("Reset all patches") { store.resetAll() }
                    Button("Clean cache & temp") { store.cleanCache() }
                    Button("Free Fire on App Store") { GameLauncher.openStore() }
                } header: {
                    Tracked(text: "ACTIONS", size: 9, color: BK.dim, tracking: 1.4)
                }

                Section {
                    Text("BLAK v\(PatchBridge.appVersion) · build \(PatchBridge.buildNumber) · Patch Control Center for iOS")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }
            }
            .scrollContentBackground(.hidden)
            .background(BK.bg)
            .navigationTitle("SETTINGS")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func infoRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .foregroundColor(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }
}
