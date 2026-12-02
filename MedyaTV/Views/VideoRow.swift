import SwiftUI

/// Bir video / web sayfasi satiri. Tiklaninca gomulu tarayicida acilir.
struct VideoRow: View {
    @State private var showingBrowser = false

    let video: VideoItem

    var body: some View {
        Button {
            showingBrowser = true
        } label: {
            HStack(spacing: 12) {
                ChannelLogoView(url: video.logoURL, name: video.title)

                VStack(alignment: .leading, spacing: 3) {
                    Text(video.title).font(.body).foregroundColor(.white)
                    if let subtitle = video.subtitle {
                        Text(subtitle).font(.caption).foregroundColor(.gray)
                    }
                }

                Spacer()

                Image(systemName: "play.circle.fill")
                    .foregroundColor(.green)
                    .font(.title3)
            }
            .padding(.vertical, 6)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .fullScreenCover(isPresented: $showingBrowser) {
            if let url = URL(string: video.webURL ?? "") {
                WebBrowserView(url: url)
            }
        }
    }
}
