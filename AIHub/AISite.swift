import Foundation

struct AISite: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var urlString: String
    var icon: String
    var isBuiltIn: Bool = false

    static let defaults: [AISite] = [
        AISite(name: "ChatGPT", urlString: "https://chatgpt.com", icon: "bubble.left.and.bubble.right.fill", isBuiltIn: true),
        AISite(name: "Claude", urlString: "https://claude.ai", icon: "sparkles", isBuiltIn: true),
        AISite(name: "Gemini", urlString: "https://gemini.google.com", icon: "star.fill", isBuiltIn: true),
        AISite(name: "DeepSeek", urlString: "https://chat.deepseek.com", icon: "brain.head.profile", isBuiltIn: true),
        AISite(name: "Kimi", urlString: "https://kimi.moonshot.cn", icon: "moon.stars.fill", isBuiltIn: true),
        AISite(name: "豆包", urlString: "https://www.doubao.com/chat/", icon: "message.fill", isBuiltIn: true),
        AISite(name: "通义千问", urlString: "https://tongyi.aliyun.com/qianwen/", icon: "cloud.fill", isBuiltIn: true),
        AISite(name: "Perplexity", urlString: "https://www.perplexity.ai", icon: "magnifyingglass.circle.fill", isBuiltIn: true)
    ]
}

final class AISiteStore: ObservableObject {
    @Published var sites: [AISite] {
        didSet { save() }
    }
    @Published var selectedSiteID: UUID

    private let storageKey = "aihub_saved_sites_v1"

    init() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([AISite].self, from: data),
           !decoded.isEmpty {
            self.sites = decoded
            self.selectedSiteID = decoded[0].id
        } else {
            self.sites = AISite.defaults
            self.selectedSiteID = AISite.defaults[0].id
        }
    }

    func addSite(name: String, urlString: String) {
        var normalized = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        if !normalized.lowercased().hasPrefix("http://") && !normalized.lowercased().hasPrefix("https://") {
            normalized = "https://" + normalized
        }
        let site = AISite(name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                          urlString: normalized,
                          icon: "globe",
                          isBuiltIn: false)
        sites.append(site)
        selectedSiteID = site.id
    }

    func deleteSites(at offsets: IndexSet) {
        sites.remove(atOffsets: offsets)
        if sites.isEmpty {
            sites = AISite.defaults
        }
        if !sites.contains(where: { $0.id == selectedSiteID }) {
            selectedSiteID = sites[0].id
        }
    }

    func resetDefaults() {
        sites = AISite.defaults
        selectedSiteID = sites[0].id
    }

    private func save() {
        if let data = try? JSONEncoder().encode(sites) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
}
