import SwiftUI

/// Ana Ekran sekmesi: oynatma listeleri, web videoları ve hızlı erişim.
struct HomeView: View {
    @EnvironmentObject private var state: AppState
    @EnvironmentObject private var player: StreamPlayer
    @State private var showingAddPlaylist = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    playlistsSection
                    videosSection
                    quickAccessSection
                }
                .padding(.horizontal)
                .padding(.bottom, 90)
            }
            .background(Color.black)
            .navigationTitle("Ana Ekran")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddPlaylist = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.green)
                    }
                }
            }
            .sheet(isPresented: $showingAddPlaylist) {
                AddPlaylistSheet()
            }
        }
    }

    // MARK: - Oynatma listeleri

    private var playlistsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Oynatma Listeleri")
                .font(.title2.bold())
                .foregroundColor(.white)

            ForEach(state.playlists) { playlist in
                PlaylistRow(playlist: playlist) {
                    Task { await loadPlaylist(playlist) }
                } onDelete: {
                    state.removePlaylist(playlist)
                }
            }

            Button {
                showingAddPlaylist = true
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "plus")
                    Text("Oynatma Listesi veya Video Ekle")
                }
                .font(.headline)
                .foregroundColor(.green)
            }
            .padding(.top, 4)
        }
    }

    // MARK: - Videolar

    private var videosSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Videolar")
                .font(.title2.bold())
                .foregroundColor(.white)

            if DiscoverView.builtInVideos.isEmpty {
                Text("Henüz video eklenmedi")
                    .foregroundColor(.gray)
            } else {
                ForEach(DiscoverView.builtInVideos) { video in
                    VideoRow(video: video)
                }
            }
        }
    }

    // MARK: - Hızlı erişim

    private var quickAccessSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Hızlı Erişim")
                .font(.title2.bold())
                .foregroundColor(.white)

            ForEach(DiscoverView.quickLinks) { link in
                LinkRow(link: link)
            }
        }
    }

    private func loadPlaylist(_ playlist: Playlist) async {
        guard let url = URL(string: playlist.url) else { return }
        state.isLoading = true
        defer { state.isLoading = false }
        do {
            let channels = try await PlaylistLoader.load(from: url)
            state.updatePlaylistCount(playlist.id, count: channels.count)
            state.channels = channels
            state.statusMessage = "\(playlist.name): \(channels.count) kanal yüklendi"
        } catch {
            state.statusMessage = "Hata: \(error.localizedDescription)"
        }
    }
}

/// Tek bir oynatma listesi kartı.
struct PlaylistRow: View {
    @EnvironmentObject private var state: AppState
    let playlist: Playlist
    let onTap: () -> Void
    let onDelete: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                ZStack {
                    Circle().fill(Color.green.opacity(0.15))
                    Image(systemName: "list.bullet.rectangle")
                        .foregroundColor(.green)
                }
                .frame(width: 52, height: 52)

                VStack(alignment: .leading, spacing: 4) {
                    Text(playlist.name)
                        .font(.title3)
                        .foregroundColor(.white)
                    HStack(spacing: 8) {
                        Text("\(playlist.channelCount)")
                            .font(.headline)
                            .foregroundColor(.green)
                        Text("kanal")
                            .foregroundColor(.gray)
                    }
                }
                Spacer()
            }
            .padding(14)
            .background(Color(white: 0.08))
            .cornerRadius(16)
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(role: .destructive, action: onDelete) {
                Label("Sil", systemImage: "trash")
            }
        }
    }
}
