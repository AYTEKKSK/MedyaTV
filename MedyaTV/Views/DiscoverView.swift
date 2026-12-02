import SwiftUI

/// Keşfet sekmesi: hazır video listesi ve hızlı bağlantılar.
struct DiscoverView: View {
    @EnvironmentObject private var player: StreamPlayer
    @State private var showingBrowser = false
    @State private var browserURL: URL?

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    section(title: "Videolar") {
                        ForEach(Self.builtInVideos) { video in
                            VideoRow(video: video)
                        }
                    }

                    section(title: "Hızlı Erişim") {
                        ForEach(Self.quickLinks) { link in
                            LinkRow(link: link)
                        }
                    }

                    section(title: "Tarayıcı") {
                        Button {
                            browserURL = URL(string: "https://www.google.com")
                            showingBrowser = true
                        } label: {
                            HStack {
                                Image(systemName: "safari.fill")
                                    .foregroundColor(.green)
                                Text("İnternette gezin")
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.gray)
                            }
                            .foregroundColor(.white)
                            .padding(14)
                            .background(Color(white: 0.08))
                            .cornerRadius(12)
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 90)
            }
            .background(Color.black)
            .navigationTitle("Keşfet")
        }
        .fullScreenCover(isPresented: $showingBrowser) {
            if let url = browserURL {
                WebBrowserView(url: url)
            }
        }
    }

    private func section<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.title2.bold()).foregroundColor(.white)
            content()
        }
    }

    /// Hazır video kaynakları.
    static let builtInVideos: [VideoItem] = [
        VideoItem(title: "YouTube", subtitle: "YouTube",
                 webURL: "https://m.youtube.com",
                 logoURL: "https://www.youtube.com/favicon.ico"),
        VideoItem(title: "Google", subtitle: "Arama motoru",
                 webURL: "https://www.google.com",
                 logoURL: "https://www.google.com/favicon.ico"),
        VideoItem(title: "Twitch", subtitle: "Canlı yayın",
                 webURL: "https://m.twitch.tv",
                 logoURL: "https://static-cdn.jtvnw.net/favicon.ico"),
        VideoItem(title: "TikTok", subtitle: "Kısa videolar",
                 webURL: "https://m.tiktok.com",
                 logoURL: "https://www.tiktok.com/favicon.ico"),
        VideoItem(title: "Instagram", subtitle: "Paylaşımlar",
                 webURL: "https://m.instagram.com",
                 logoURL: "https://www.instagram.com/favicon.ico"),
        VideoItem(title: "Vimeo", subtitle: "Videolar",
                 webURL: "https://vimeo.com",
                 logoURL: "https://vimeo.com/favicon.ico"),
        VideoItem(title: "Dailymotion", subtitle: "Videolar",
                 webURL: "https://www.dailymotion.com",
                 logoURL: "https://www.dailymotion.com/favicon.ico"),
        VideoItem(title: "iQIYI", subtitle: "Asya dizileri",
                 webURL: "https://www.iqiyi.com",
                 logoURL: "https://www.iqiyi.com/favicon.ico"),
        VideoItem(title: "HBO Max", subtitle: "Dizi ve film",
                 webURL: "https://www.max.com",
                 logoURL: "https://www.max.com/favicon.ico"),
        VideoItem(title: "Peacock", subtitle: "Dizi ve film",
                 webURL: "https://www.peacocktv.com",
                 logoURL: "https://www.peacocktv.com/favicon.ico"),
        VideoItem(title: "Paramount+", subtitle: "Dizi ve film",
                 webURL: "https://www.paramountplus.com",
                 logoURL: "https://www.paramountplus.com/favicon.ico"),
        VideoItem(title: "Crunchyroll", subtitle: "Anime",
                 webURL: "https://www.crunchyroll.com",
                 logoURL: "https://www.crunchyroll.com/favicon.ico"),
        VideoItem(title: "Rakuten Viki", subtitle: "Asya dizileri",
                 webURL: "https://www.viki.com",
                 logoURL: "https://www.viki.com/favicon.ico"),
        VideoItem(title: "Tubi", subtitle: "Ücretsiz dizi ve film",
                 webURL: "https://tubitv.com",
                 logoURL: "https://tubitv.com/favicon.ico")
    ]

    /// Favoriler ekranındaki hızlı bağlantı listesi.
    static let quickLinks: [VideoItem] = [
        VideoItem(title: "Google", subtitle: "Arama motoru",
                 webURL: "https://www.google.com",
                 logoURL: "https://www.google.com/favicon.ico"),
        VideoItem(title: "YouTube", subtitle: "YouTube",
                 webURL: "https://m.youtube.com",
                 logoURL: "https://www.youtube.com/favicon.ico"),
        VideoItem(title: "TikTok", subtitle: "Kısa videolar",
                 webURL: "https://m.tiktok.com",
                 logoURL: "https://www.tiktok.com/favicon.ico"),
        VideoItem(title: "Twitch", subtitle: "Canlı yayın",
                 webURL: "https://m.twitch.tv",
                 logoURL: "https://static-cdn.jtvnw.net/favicon.ico"),
        VideoItem(title: "Vimeo", subtitle: "Videolar",
                 webURL: "https://vimeo.com",
                 logoURL: "https://vimeo.com/favicon.ico"),
        VideoItem(title: "Dailymotion", subtitle: "Videolar",
                 webURL: "https://www.dailymotion.com",
                 logoURL: "https://www.dailymotion.com/favicon.ico"),
        VideoItem(title: "Instagram", subtitle: "Paylaşımlar",
                 webURL: "https://m.instagram.com",
                 logoURL: "https://www.instagram.com/favicon.ico"),
        VideoItem(title: "iQIYI", subtitle: "Asya dizileri",
                 webURL: "https://www.iqiyi.com",
                 logoURL: "https://www.iqiyi.com/favicon.ico"),
        VideoItem(title: "HBO Max", subtitle: "Dizi ve film",
                 webURL: "https://www.max.com",
                 logoURL: "https://www.max.com/favicon.ico"),
        VideoItem(title: "Peacock", subtitle: "Dizi ve film",
                 webURL: "https://www.peacocktv.com",
                 logoURL: "https://www.peacocktv.com/favicon.ico"),
        VideoItem(title: "Paramount+", subtitle: "Dizi ve film",
                 webURL: "https://www.paramountplus.com",
                 logoURL: "https://www.paramountplus.com/favicon.ico"),
        VideoItem(title: "Crunchyroll", subtitle: "Anime",
                 webURL: "https://www.crunchyroll.com",
                 logoURL: "https://www.crunchyroll.com/favicon.ico"),
        VideoItem(title: "Rakuten Viki", subtitle: "Asya dizileri",
                 webURL: "https://www.viki.com",
                 logoURL: "https://www.viki.com/favicon.ico"),
        VideoItem(title: "Tubi", subtitle: "Ücretsiz dizi ve film",
                 webURL: "https://tubitv.com",
                 logoURL: "https://tubitv.com/favicon.ico")
    ]
}

/// Bir video / bağlantı satırı.
struct VideoRow: View {
    let video: VideoItem

    var body: some View {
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
        .onTapGesture {
            // Keşfet sekmesindeki bağlantılar Favoriler ekranından açılır.
        }
    }
}
