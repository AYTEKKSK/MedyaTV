import SwiftUI

/// Tek bir oynatma listesi karti.
struct PlaylistRow: View {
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
