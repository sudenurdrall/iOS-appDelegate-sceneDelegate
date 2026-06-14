import Foundation

// MARK: - CountryService
// Uses the free, no-key-required RestCountries v3 API
// https://restcountries.com

final class CountryService {
    static let shared = CountryService()
    private init() {}

    private let session = URLSession.shared

    // Fields we need — keeps response small
    private let fields = "cca2,name,capital,region,subregion,population,area,flags,languages"

    func fetchAllCountries(completion: @escaping (Result<[Country], Error>) -> Void) {
        let urlString = "https://restcountries.com/v3.1/all?fields=\(fields)"
        guard let url = URL(string: urlString) else { return }
        print("🌐 [CountryService] fetchAllCountries — \(url)")

        session.dataTask(with: url) { data, _, error in
            if let error = error {
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }
            guard let data = data else { return }
            do {
                let raw = try JSONDecoder().decode([RestCountryResponse].self, from: data)
                let countries = raw
                    .map { $0.toCountry() }
                    .sorted { $0.commonName < $1.commonName }
                print("🌐 [CountryService] got \(countries.count) countries")
                DispatchQueue.main.async { completion(.success(countries)) }
            } catch {
                print("🌐 [CountryService] decode error: \(error)")
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }.resume()
    }
}
