import SwiftUI

/// Bir web bağlantısı satiri. Tiklaninca gomulu tarayicida acilir.
struct LinkRow: View {
    @EnvironmentObject private var appState: AppState
    @State private var showingBrowser = false

    let link: VideoItem

    var body: some View {
        Button {
            showingBrowser = true
        } label: {
            HStack(spacing: 12) {
                ChannelLogoView(url: link.logoURL, name: link.title)

                VStack(alignment: .leading, spacing: 3) {
                    Text(link.title)
                        .font(.body)
                        .foregroundColor(.white)
                    if let subtitle = link.subtitle {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }

                Spacer()

                Image(systemName: "arrow.up.right")
                    .foregroundColor(.gray)
            }
            .padding(.vertical, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .fullScreenCover(isPresented: $showingBrowser) {
            if let url = URL(string: link.webURL ?? "") {
                WebBrowserView(url: url)
            }
        }
    }
}
