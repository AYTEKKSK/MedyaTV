import SwiftUI

/// Ana Ekran sekmesi.
struct HomeView: View {
    @EnvironmentObject private var state: AppState
    @EnvironmentObject private var player: StreamPlayer
    @State private var showingAddPlaylist = false
    @State private var showingChannels = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if let message = state.statusMessage {
                        statusBanner(message)
                    }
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
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showingChannels = true
                    } label: {
                        Label("Kanallar", systemImage: "list.bullet.rectangle")
                    }
                }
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
            .navigationDestination(isPresented: $showingChannels) {
                ChannelsView()
            }
        }
    }

    private func statusBanner(_ message: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "info.circle.fill")
                .foregroundColor(.green)
            Text(message)
                .font(.footnote)
                .foregroundColor(.white)
            Spacer()
        }
        .padding(12)
        .background(Color.green.opacity(0.12))
        .cornerRadius(12)
        .onTapGesture { state.statusMessage = nil }
    }

    // MARK: - Oynatma listeleri

    private var playlistsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Oynatma Listeleri")
                    .font(.title2.bold())
                    .foregroundColor(.white)
                Spacer()
                if state.isLoading {
                    ProgressView().tint(.green)
                }
            }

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
            HStack {
                Text("Videolar")
                    .font(.title2.bold())
                    .foregroundColor(.white)
                Spacer()
                Text("\(DiscoverView.builtInVideos.count)")
                    .font(.headline)
                    .foregroundColor(.green)
                Text("video")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }

            ForEach(DiscoverView.builtInVideos) { video in
                VideoRow(video: video)
            }
        }
    }

    // MARK: - Hizli erisim

    private var quickAccessSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Hizli Erisim")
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
        state.statusMessage = nil
        defer { state.isLoading = false }
        do {
            let channels = try await PlaylistLoader.load(from: url)
            state.updatePlaylistCount(playlist.id, count: channels.count)
            state.channels = channels
            state.statusMessage = "\(playlist.name): \(channels.count) kanal yuklendi"
        } catch {
            state.statusMessage = "Hata: \(error.localizedDescription)"
        }
    }
}
