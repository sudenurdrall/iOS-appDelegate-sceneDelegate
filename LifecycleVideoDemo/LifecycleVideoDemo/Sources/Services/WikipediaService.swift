import Foundation

// MARK: - WikipediaService
// Uses the free, no-key Wikipedia REST API.
// https://tr.wikipedia.org/api/rest_v1/page/summary/{title}

final class WikipediaService {
    static let shared = WikipediaService()
    private init() {}

    private let session = URLSession.shared

    struct Summary: Decodable {
        let extract: String
        let thumbnail: Thumbnail?

        struct Thumbnail: Decodable {
            let source: String
        }
    }

    /// Fetches the Turkish Wikipedia page summary + thumbnail for a city.
    /// Falls back to English Wikipedia if the Turkish page is not found.
    func fetchSummary(wikiTitle: String, completion: @escaping (Summary?) -> Void) {
        let encoded = wikiTitle
            .replacingOccurrences(of: " ", with: "_")
            .addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? wikiTitle

        fetch(urlStr: "https://tr.wikipedia.org/api/rest_v1/page/summary/\(encoded)",
              wikiTitle: wikiTitle) { summary in
            if summary != nil {
                completion(summary)
            } else {
                // Türkçe Wikipedia'da bulunamadıysa İngilizce'ye düş
                self.fetch(urlStr: "https://en.wikipedia.org/api/rest_v1/page/summary/\(encoded)",
                           wikiTitle: wikiTitle,
                           completion: completion)
            }
        }
    }

    private func fetch(urlStr: String, wikiTitle: String, completion: @escaping (Summary?) -> Void) {
        guard let url = URL(string: urlStr) else { completion(nil); return }

        var req = URLRequest(url: url)
        req.setValue("GezginApp/1.0 (iOS; lifecycle demo)", forHTTPHeaderField: "User-Agent")

        session.dataTask(with: req) { data, response, error in
            if let e = error {
                print("🌐 [WikipediaService] hata — \(wikiTitle): \(e.localizedDescription)")
                DispatchQueue.main.async { completion(nil) }
                return
            }
            guard let data = data,
                  let http = response as? HTTPURLResponse, http.statusCode == 200 else {
                DispatchQueue.main.async { completion(nil) }
                return
            }
            let summary = try? JSONDecoder().decode(Summary.self, from: data)
            DispatchQueue.main.async { completion(summary) }
        }.resume()
    }
}
