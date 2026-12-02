import SwiftUI

/// Kanal listesi ekrani: arama, gruplama, favoriler.
struct ChannelsView: View {
    @EnvironmentObject private var state: AppState
    @EnvironmentObject private var player: StreamPlayer
    @State private var searchText: String = ""

    var body: some View {
        NavigationStack {
            List {
                if filtered.isEmpty {
                    ContentUnavailableView(
                        "Kanal bulunamadı",
                        systemImage: "tv.slash",
                        description: Text("Ana ekrandan bir oynatma listesi yukleyin")
                    )
                } else {
                    ForEach(groups, id: \.name) { group in
                        Section(group.name) {
                            ForEach(group.channels) { channel in
                                ChannelRow(channel: channel)
                            }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Color.black)
            .navigationTitle("Kanallar")
            .searchable(text: $searchText, prompt: "Kanal ara")
            .refreshable {
                await reload()
            }
        }
        .task {
            if state.channels.isEmpty {
                await reload()
            }
        }
    }

    private var filtered: [Channel] {
        guard !searchText.isEmpty else { return state.channels }
        let query = searchText.lowercased()
        return state.channels.filter {
            $0.name.lowercased().contains(query) || $0.group.lowercased().contains(query)
        }
    }

    private var groups: [(name: String, channels: [Channel])] {
        ChannelGroup.grouped(filtered)
    }

    private func reload() async {
        guard let playlist = state.playlists.first,
              let url = URL(string: playlist.url) else { return }
        state.isLoading = true
        defer { state.isLoading = false }
        do {
            let channels = try await PlaylistLoader.load(from: url)
            state.channels = channels
            state.updatePlaylistCount(playlist.id, count: channels.count)
        } catch {
            state.statusMessage = "Hata: \(error.localizedDescription)"
        }
    }
}
