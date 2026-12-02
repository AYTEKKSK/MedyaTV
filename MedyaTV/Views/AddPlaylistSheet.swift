import SwiftUI

/// Yeni oynatma listesi / video ekleme formu.
struct AddPlaylistSheet: View {
    @EnvironmentObject private var state: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var url: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Liste adı")) {
                    TextField("Örn. Türkçe Kanallar", text: $name)
                }
                Section(header: Text("M3U adresi")) {
                    TextField("https://.../liste.m3u", text: $url)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                }
                Section {
                    Text("Liste adresi M3U veya M3U8 formatında olmalıdır. Yüklenen kanal sayısı listede görünür.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Liste Ekle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("İptal") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Ekle") {
                        state.addPlaylist(name: name, url: url)
                        dismiss()
                    }
                    .disabled(url.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
