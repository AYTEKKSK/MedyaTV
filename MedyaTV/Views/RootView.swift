import SwiftUI

/// Alt sekme çubuğunu içeren ana ekran.
struct RootView: View {
    @EnvironmentObject private var state: AppState
    @EnvironmentObject private var player: StreamPlayer
    @State private var selectedTab: AppTab = .home
    @State private var showingStatus = false

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem { Label("Ana Ekran", systemImage: "house.fill") }
                .tag(AppTab.home)

            FavoritesView()
                .tabItem { Label("Favoriler", systemImage: "heart.fill") }
                .tag(AppTab.favorites)

            MapNavigationView()
                .tabItem { Label("Navigasyon", systemImage: "map.fill") }
                .tag(AppTab.navigation)

            DiscoverView()
                .tabItem { Label("Keşfet", systemImage: "safari.fill") }
                .tag(AppTab.discover)

            SettingsView()
                .tabItem { Label("Ayarlar", systemImage: "gearshape.fill") }
                .tag(AppTab.settings)
        }
        .tint(.green)
        .onChange(of: state.statusMessage) { _, newValue in
            showingStatus = newValue != nil
        }
        .alert("Bilgi", isPresented: $showingStatus) {
            Button("Tamam") { state.clearStatus() }
        } message: {
            Text(state.statusMessage ?? "")
        }

        .overlay(alignment: .bottom) {
            MiniPlayerBar()
        }
        .preferredColorScheme(.dark)
    }
}

enum AppTab: Hashable {
    case home, favorites, navigation, discover, settings
}
