import Foundation

// MARK: - Country (RestCountries v3)

struct Country: Identifiable, Hashable {
    let id: String          // cca2, e.g. "TR"
    let cca2: String
    let commonName: String
    let officialName: String
    let capital: [String]
    let region: String
    let subregion: String
    let population: Int
    let area: Double
    let flagPNG: String     // reliable CDN URL
    let languages: [String]

    var capitalText: String { capital.first ?? "—" }

    var populationFormatted: String {
        let n = Double(population)
        if n >= 1_000_000_000 { return String(format: "%.2f Mr", n / 1_000_000_000) }
        if n >= 1_000_000     { return String(format: "%.1f Mn", n / 1_000_000) }
        if n >= 1_000         { return String(format: "%.0f B", n / 1_000) }
        return "\(population)"
    }

    var areaFormatted: String {
        if area <= 0 { return "—" }
        if area >= 1_000_000 { return String(format: "%.1f Mn km²", area / 1_000_000) }
        return String(format: "%.0f km²", area)
    }

    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (lhs: Country, rhs: Country) -> Bool { lhs.id == rhs.id }
}

// MARK: - RestCountries response

struct RestCountryResponse: Decodable {
    let cca2: String
    let name: Name
    let capital: [String]?
    let region: String
    let subregion: String?
    let population: Int
    let area: Double?
    let flags: Flags
    let languages: [String: String]?

    struct Name: Decodable {
        let common: String
        let official: String
    }

    struct Flags: Decodable {
        let png: String
    }

    func toCountry() -> Country {
        Country(
            id: cca2,
            cca2: cca2,
            commonName: name.common,
            officialName: name.official,
            capital: capital ?? [],
            region: region,
            subregion: subregion ?? "",
            population: population,
            area: area ?? 0,
            flagPNG: flags.png,
            languages: languages.map { Array($0.values) } ?? []
        )
    }
}
