import SwiftUI

/// Ayarlar sekmesi.
struct SettingsView: View {
    @EnvironmentObject private var state: AppState
    @AppStorage("adblocker.acitf") private var adsRemoved = false
    @AppStorage("language.followSystem") private var followSystem = true

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Tercihler")) {
                    LabeledContent("Dil", value: followSystem ? "Sistemi İzle" : "Türkçe")
                    Toggle("Reklamları Kaldır", isOn: $adsRemoved)
                }

                Section(header: Text("Yasal")) {
                    Link("Hizmet Koşulları", destination: URL(string: "https://example.com/terms")!)
                    Link("Gizlilik Politikası", destination: URL(string: "https://example.com/privacy")!)
                    Link("Kullanım Koşulları (EULA)", destination: URL(string: "https://example.com/eula")!)
                }

                Section(header: Text("Hakkında")) {
                    LabeledContent("Sürüm", value: appVersion)
                    LabeledContent("Kanal sayısı", value: "\(state.channels.count)"),
                    LabeledContent("Liste sayısı", value: "\(state.playlists.count)"),
                }
            }
            .navigationTitle("Ayarlar")
        }
    }

    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}
