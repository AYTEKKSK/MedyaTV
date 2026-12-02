import Foundation

/// M3U / M3U8 çalma listesi ayrıştırıcı.
/// #EXTINF satırlarındaki tvg-name, tvg-logo, group-title ve tvg-attributes alanlarını okur.
enum M3UParser {

    static func parse(_ text: String) -> [Channel] {
        var channels: [Channel] = []
        var pendingName: String?
        var pendingGroup = "Diğer"
        var pendingLogo: String?
        var pendingResolution: String?

        for rawLine in text.components(separatedBy: .newlines) {
            let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            if line.isEmpty { continue }

            if line.hasPrefix("#EXTINF:") {
                let attributes = parseAttributes(String(line.dropFirst("#EXTINF:".count)))
                pendingName = attributes["tvg-name"] ?? attributes["name"]
                pendingGroup = normalizeGroup(attributes["group-title"])
                pendingLogo = attributes["tvg-logo"] ?? attributes["logo"]
                pendingResolution = attributes["tvg-chno"]
                if pendingName == nil {
                    let parts = line.components(separatedBy: ",")
                    if parts.count > 1 {
                        pendingName = parts[1].trimmingCharacters(in: .whitespaces)
                    }
                }
            } else if line.hasPrefix("#EXTGRP:") {
                pendingGroup = normalizeGroup(String(line.dropFirst("#EXTGRP:".count)))
            } else if line.hasPrefix("#") {
                continue
            } else {
                guard var name = pendingName, !name.isEmpty else {
                    pendingName = nil
                    continue
                }
                guard var url = URL(string: line),
                      let scheme = url.scheme?.lowercased(),
                      scheme == "http" || scheme == "https" else {
                    pendingName = nil
                    continue
                }
                // Bazı listeler kanal adını "#all" gibi bir çapa ile ekler.
                // URL.fragment salt-okunur olduğu için yeni URL kurulur.
                if let fragment = url.fragment,
                   fragment != "all",
                   !fragment.isEmpty,
                   var components = URLComponents(url: url, resolvingAgainstBaseURL: false) {
                    components.fragment = nil
                    url = components.url ?? url
                }
                channels.append(
                    Channel(name: name,
                             group: pendingGroup,
                             url: url.absoluteString,
                             logoURL: pendingLogo,
                             resolution: pendingResolution)
                )
                pendingName = nil
                pendingLogo = nil
                pendingResolution = nil
            }
        }
        return channels
    }

    private static func parseAttributes(_ text: String) -> [String: String] {
        var result: [String: String] = [:]
        let pattern = "([A-Za-z0-9_-]+)=\\\"([^\\\"]*)\\\""
        if let regex = try? NSRegularExpression(pattern: pattern) {
            let ns = text as NSString
            for match in regex.matches(in: text, range: NSRange(location: 0, length: ns.length)) {
                guard match.numberOfRanges >= 3,
                      let keyRange = Range(match.range(at: 1), in: text),
                      let valueRange = Range(match.range(at: 2), in: text) else { continue }
                result[String(text[keyRange]).lowercased()] = String(text[valueRange])
            }
        }
        if result["tvg-name"] == nil {
            let stripped = stripAttributes(text)
            let name = stripped.components(separatedBy: ",").last?
                .trimmingCharacters(in: .whitespaces) ?? ""
            if !name.isEmpty { result["name"] = name }
        }
        return result
    }

    private static func stripAttributes(_ text: String) -> String {
        guard let regex = try? NSRegularExpression(pattern: "[A-Za-z0-9_-]+=\\\"[^\\\"]*\\\"") else { return text }
        let ns = text as NSString
        let stripped = regex.stringByReplacingMatches(in: text,
                                                  range: NSRange(location: 0, length: ns.length),
                                                  withTemplate: "")
        return stripped.replacingOccurrences(of: ",,", with: ",")
    }

    private static func normalizeGroup(_ raw: String?) -> String {
        guard let raw, !raw.isEmpty else { return "Diğer" }
        let lower = raw.lowercased()

        let metaMarkers = ["tüm kanallar", "top 50", "tum kanallar", "sıralı", "sirali", "ulusal"]
        if metaMarkers.contains(where: { lower.contains($0) }) { return "Ulusal" }

        let map: [(String, String)] = [
            ("news", "Haber"), ("haber", "Haber"),
            ("belgesel", "Belgesel"), ("documentary", "Belgesel"),
            ("spor", "Spor"), ("sports", "Spor"),
            ("çocuk", "Çocuk"), ("cocuk", "Çocuk"), ("kids", "Çocuk"),
            ("dizi", "Dizi"), ("series", "Dizi"),
            ("sinema", "Sinema"), ("movie", "Sinema"),
            ("müzik", "Müzik"), ("muzik", "Müzik"), ("music", "Müzik"),
            ("yaşam", "Yaşam"), ("yasam", "Yaşam"), ("lifestyle", "Yaşam"),
            ("yabancı", "Yabancı"), ("yabanci", "Yabancı"), ("international", "Yabancı"),
            ("eğitim", "Eğitim"), ("egitim", "Eğitim"), ("education", "Eğitim"),
            ("yerel", "Yerel"), ("local", "Yerel"), ("relig", "Dini"), ("dini", "Dini"),
            ("showcase", "Tanıtım"), ("tanitim", "Tanıtım"), ("video", "Video"),
            ("adult", "Yetişkin"), ("xxx", "Yetişkin")
        ]
        for (key, value) in map where lower.contains(key) { return value }
        return raw.capitalized
    }
}
