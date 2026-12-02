import SwiftUI
import AVKit

/// Tam ekran video oynatıcı.
struct PlayerView: View {
    @EnvironmentObject private var player: StreamPlayer
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 16) {
                if let channel = player.currentChannel {
                    ChannelLogoView(url: channel.logoURL, name: channel.name)
                        .frame(width: 80, height: 80)

                    Text(channel.name)
                        .font(.title2.bold())
                        .foregroundColor(.white)

                    Text(channel.group)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }

                if player.isBuffering {
                    ProgressView().tint(.green)
                }

                if let error = player.errorMessage {
                    Text(error)
                        .font(.footnote)
                        .foregroundColor(.red)
                        .padding(.horizontal, 30)
                }

                Spacer()

                HStack(spacing: 40) {
                    Button {
                        player.togglePlayPause()
                    } label: {
                        Image(systemName: player.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.green)
                    }

                    Button {
                        player.stop()
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 46))
                            .foregroundColor(.gray)
                    }
                }

                Spacer()

                if let channel = player.currentChannel {
                    Label("CANLI", systemImage: "dot.radiowaves.left.and.right")
                        .font(.caption.bold())
                        .foregroundColor(.green)
                }
            }
            .padding()
        }
        .overlay(alignment: .topTrailing) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(12)
            }
            .padding(.top, 40)
            .padding(.trailing, 16)
        }
    }
}
