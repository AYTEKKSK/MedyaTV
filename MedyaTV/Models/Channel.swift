import Foundation

/// Bir canlı yayın kanalı.
struct Channel: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var group: String
    var url: String
    var logoURL: String?
    var resolution: String?
    var isFavorite: Bool
    /// Kanal adından türetilen, listede arama için kullanılan küçük harf anahtar.
    var searchKey: String { name.lowercased() }

    init(id: UUID = UUID(), name: String, group: String, url: String,
         logoURL: String? = nil, resolution: String? = nil, isFavorite: Bool = false) {
        self.id = id
        self.name = name
        self.group = group
        self.url = url
        self.logoURL = logoURL
        self.resolution = resolution
        self.isFavorite = isFavorite
    }
}

/// Bir oynatma listesi kaynağı.
struct Playlist: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var url: String
    var channelCount: Int
    var addedAt: Date

    init(id: UUID = UUID(), name: String, url: String, channelCount: Int = 0, addedAt: Date = Date()) {
        self.id = id
        self.name = name
        self.url = url
        self.channelCount = channelCount
        self.addedAt = addedAt
    }
}

/// Bir video / web sayfası kaydı (Keşfet sekmesi için).
struct VideoItem: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var subtitle: String?
    /// Doğrudan oynatılabilir HLS adresi (nil ise web olarak açılır).
    var streamURL: String?
    /// WKWebView içinde açılacak adres.
    var webURL: String?
    var logoURL: String?

    init(id: UUID = UUID(), title: String, subtitle: String? = nil,
         streamURL: String? = nil, webURL: String? = nil, logoURL: String? = nil) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.streamURL = streamURL
        self.webURL = webURL
        self.logoURL = logoURL
    }
}
/// Kanallari gruplara ayirir.
enum ChannelGroup {
    static func grouped(_ channels: [Channel]) -> [(name: String, channels: [Channel])] {
        let order = [
            "Ulusal", "Haber", "Spor", "Çocuk", "Belgesel", "Dizi",
            "Sinema", "Müzik", "Yaşam", "Yabancı", "Eğitim", "Dini",
            "Yerel", "Video", "Yetişkin", "Diğer"
        ]
        let groups = Dictionary(grouping: channels, by: { $0.group })

        let known = order.compactMap { name -> (String, [Channel])? in
            guard let list = groups[name], !list.isEmpty else { return nil }
            return (name, list.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending })
        }

        let extra = groups.keys
            .filter { !order.contains($0) }
            .sorted()
            .compactMap { name -> (String, [Channel])? in
                guard let list = groups[name], !list.isEmpty else { return nil }
                return (name, list.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending })
            }

        return known + extra
    }
}
