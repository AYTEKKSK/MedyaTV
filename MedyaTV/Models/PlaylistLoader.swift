import Foundation

/// Uzak M3U listelerini indirir ve ayristirir.
enum PlaylistLoader {

    /// Yerlesik kaynaklar. iptv-org tarafindan gunluk olarak guncellenir.
    static let builtInSources: [Playlist] = [
        Playlist(name: "Türkiye Kanalları",
                 url: "https://iptv-org.github.io/iptv/countries/tr.m3u"),
        Playlist(name: "Türkçe Kanallar",
                 url: "https://iptv-org.github.io/iptv/languages/tur.m3u"),
        Playlist(name: "iptv-org.github.io",
                 url: "https://iptv-org.github.io/iptv/index.m3u"),
        Playlist(name: "index",
                 url: "https://iptv-org.github.io/iptv/index.category.m3u")
    ]

    static func load(from url: URL) async throws -> [Channel] {
        var request = URLRequest(url: url)
        request.timeoutInterval = 40
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X)",
                        forHTTPHeaderField: "User-Agent")

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw LoaderError.invalidResponse
        }
        guard (200..<300).contains(http.statusCode) else {
            throw LoaderError.httpStatus(http.statusCode)
        }
        guard let text = String(data: data, encoding: .utf8)
              ?? String(data: data, encoding: .isoLatin1) else {
            throw LoaderError.invalidEncoding
        }

        return M3UParser.parse(text)
    }

    enum LoaderError: LocalizedError {
        case invalidResponse
        case httpStatus(Int)
        case invalidEncoding

        var errorDescription: String? {
            switch self {
            case .invalidResponse:
                return "Sunucu yaniti okunamadi"
            case .httpStatus(let code):
                return "Sunucu hatasi (HTTP \(code))"
            case .invalidEncoding:
                return "Liste okunamadi"
            }
        }
    }
}
