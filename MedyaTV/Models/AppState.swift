import Foundation
import Combine

/// Uygulamanın ana durumu: sekmeler, favoriler, ayarlar.
@MainActor
final class AppState: ObservableObject {

    @Published var channels: [Channel] = []
    @Published var playlists: [Playlist] = []
    @Published var favorites: [Channel] = []
    @Published var searchText: String = ""
    @Published var statusMessage: String?
    @Published var isLoading: Bool = false

    /// Favoriler kalıcı olarak saklanır.
    private let favoritesKey = "favorites.v1"
    /// Eklenen oynatma listeleri kalıcı olarak saklanır.
    private let playlistsKey = "playlists.v1"

    init() {
        loadFavorites()
        loadPlaylists()
    }

    // MARK: - Favoriler

    func toggleFavorite(_ channel: Channel) {
        if let index = favorites.firstIndex(where: { $0.url == channel.url }) {
            favorites.remove(at: index)
        } else {
            var copy = channel
            copy.isFavorite = true
            favorites.insert(copy, at: 0)
        }
        saveFavorites()
        syncFavoriteFlags()
    }

    func isFavorite(_ channel: Channel) -> Bool {
        favorites.contains { $0.url == channel.url }
    }

    private func syncFavoriteFlags() {
        let urls = Set(favorites.map(\.url))
        channels = channels.map { channel in
            var copy = channel
            copy.isFavorite = urls.contains(channel.url)
            return copy
        }
    }

    private func loadFavorites() {
        guard let data = UserDefaults.standard.data(forKey: favoritesKey),
              let decoded = try? JSONDecoder().decode([Channel].self, from: data) else { return }
        favorites = decoded
    }

    private func saveFavorites() {
        guard let data = try? JSONEncoder().encode(favorites) else { return }
        UserDefaults.standard.set(data, forKey: favoritesKey)
    }

    // MARK: - Oynatma listeleri

    func addPlaylist(name: String, url: String) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedURL = url.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedURL.isEmpty, URL(string: trimmedURL) != nil else {
            statusMessage = "Geçersiz adres"
            return
        }

        let displayName = trimmedName.isEmpty ? (URL(string: trimmedURL)?.host ?? trimmedURL) : trimmedName
        guard !playlists.contains(where: { $0.url == trimmedURL }) else {
            statusMessage = "Bu liste zaten ekli"
            return
        }

        playlists.insert(Playlist(name: displayName, url: trimmedURL), at: 0)
        savePlaylists()
    }

    func removePlaylist(_ playlist: Playlist) {
        playlists.removeAll { $0.id == playlist.id }
        savePlaylists()
    }

    func updatePlaylistCount(_ playlistID: UUID, count: Int) {
        guard let index = playlists.firstIndex(where: { $0.id == playlistID }) else { return }
        playlists[index].channelCount = count
        savePlaylists()
    }

    private func loadPlaylists() {
        guard let data = UserDefaults.standard.data(forKey: playlistsKey),
              let decoded = try? JSONDecoder().decode([Playlist].self, from: data) else { return }
        playlists = decoded
    }

    private func savePlaylists() {
        guard let data = try? JSONEncoder().encode(playlists) else { return }
        UserDefaults.standard.set(data, forKey: playlistsKey)
    }

    /// Durum mesajini temizler.

    /// Durum mesajini temizler.
    func clearStatus() {
        statusMessage = nil
    }
    var filteredChannels: [Channel] {
        guard !searchText.isEmpty else { return channels }
        let query = searchText.lowercased()
        return channels.filter {
            $0.name.lowercased().contains(query) || $0.group.lowercased().contains(query)
        }
    }
}
