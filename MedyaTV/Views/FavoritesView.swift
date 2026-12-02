import SwiftUI

/// Favoriler sekmesi: yıldızlanan kanallar.
struct FavoritesView: View {
    @EnvironmentObject private var state: AppState

    var body: some View {
        NavigationStack {
            Group {
                if state.favorites.isEmpty {
                    emptyState
                } else {
                    List {
                        Section(header: Text("Kanallar")) {
                            ForEach(state.favorites) { channel in
                                ChannelRow(channel: channel, showsFavorite: true)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .background(Color.black)
            .navigationTitle("Favoriler")
        }
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "heart")
                .font(.system(size: 48))
                .foregroundColor(.green)
            Text("Henüz favori kanal yok")
                .font(.title3)
                .foregroundColor(.white)
            Text("Kanal listesinden yıldıza dokunarak favorilerinize ekleyin")
                .font(.footnote)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}

/// Bir kanal satırı: logo, ad, çözünürlük, canlı rozeti ve favori yıldızı.
struct ChannelRow: View {
    @EnvironmentObject private var state: AppState
    @EnvironmentObject private var player: StreamPlayer

    let channel: Channel
    var showsFavorite: Bool = true

    var body: some View {
        HStack(spacing: 12) {
            ChannelLogoView(url: channel.logoURL, name: channel.name)

            VStack(alignment: .leading, spacing: 3) {
                Text(channel.name)
                    .font(.body)
                    .foregroundColor(.white)
                    .lineLimit(2)
                if let resolution = channel.resolution, !resolution.isEmpty {
                    Text(resolution)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                Text(channel.group)
                    .font(.caption2)
                    .foregroundColor(.gray)
            }

            Spacer(minLength: 8)

            Text("CANLI")
                .font(.caption2.bold())
                .foregroundColor(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .overlay(Capsule().stroke(Color.white.opacity(0.5), lineWidth: 1))

            if showsFavorite {
                Button {
                    state.toggleFavorite(channel)
                } label: {
                    Image(systemName: state.isFavorite(channel) ? "star.fill" : "star")
                        .foregroundColor(.green)
                        .font(.title3)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .onTapGesture {
            player.play(channel)
        }
    }
}

/// Uzaktan kanal logosu yükler, yüklenemezse baş harfleri gösterir.
struct ChannelLogoView: View {
    let url: String?
    let name: String

    @State private var loaded: UIImage?

    var body: some View {
        Group {
            if let image = loaded {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } else {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(white: 0.14))
                    .overlay(
                        Text(initials)
                            .font(.caption.bold())
                            .foregroundColor(.green)
                    )
            }
        }
        .frame(width: 46, height: 46)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .task(id: url) {
            loaded = await loadImage(url)
        }
    }

    private var initials: String {
        let words = name.split(separator: " ")
        let letters = words.prefix(2).compactMap { $0.first }
        return String(letters).uppercased()
    }

    private func loadImage(_ urlString: String?) async -> UIImage? {
        guard let urlString, let url = URL(string: urlString) else { return nil }
        do {
            var request = URLRequest(url: url)
            request.timeoutInterval = 12
            let (data, _) = try await URLSession.shared.data(for: request)
            return UIImage(data: data)
        } catch {
            return nil
        }
    }
}
