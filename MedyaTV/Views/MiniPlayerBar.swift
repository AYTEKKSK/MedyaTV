import SwiftUI

/// Alt sekme çubuğunun üzerinde görünen küçük oynatıcı.
struct MiniPlayerBar: View {
    @EnvironmentObject private var player: StreamPlayer
    @State private var showingPlayer = false

    var body: some View {
        if let channel = player.currentChannel {
            VStack {
                Spacer()
                HStack(spacing: 12) {
                    ChannelLogoView(url: channel.logoURL, name: channel.name)
                        .frame(width: 36, height: 36)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(channel.name)
                            .font(.subheadline.bold())
                            .foregroundColor(.white)
                            .lineLimit(1)
                        Text(player.isPlaying ? "CANLI" : "Duraklatıldı")
                            .font(.caption2.bold())
                            .foregroundColor(player.isPlaying ? .green : .gray)
                    }

                    Spacer()

                    Button {
                        player.togglePlayPause()
                    } label: {
                        Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                            .foregroundColor(.green)
                            .font(.title3)
                    }
                    .buttonStyle(.plain)

                    Button {
                        showingPlayer = true
                    } label: {
                        Image(systemName: "arrow.up.left.and.arrow.down.right")
                            .foregroundColor(.gray)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial)
                .overlay(alignment: .top) {
                    Rectangle().fill(Color.white.opacity(0.12)).frame(height: 0.5)
                }
            }
            .fullScreenCover(isPresented: $showingPlayer) {
                PlayerView()
            }
        }
    }
}
