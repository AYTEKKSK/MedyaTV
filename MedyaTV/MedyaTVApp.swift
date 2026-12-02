import SwiftUI
import Combine

@main
struct MedyaTVApp: App {
    @StateObject private var state = AppState()
    @StateObject private var player = StreamPlayer()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(state)
                .environmentObject(player)
                .onAppear {
                    // Başlangıçta örnek listeleri ekle.
                    if state.playlists.isEmpty {
                        for source in PlaylistLoader.builtInSources {
                            state.addPlaylist(name: source.name, url: source.url)
                        }
                    }
                }
        }
    }
}
