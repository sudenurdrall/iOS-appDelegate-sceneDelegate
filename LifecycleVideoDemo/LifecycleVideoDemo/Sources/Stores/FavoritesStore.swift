import Foundation

// MARK: - Saved types (persisted to UserDefaults as JSON)

struct SavedDestination: Codable, Equatable, Identifiable {
    var id: String { slug }
    var slug: String
    var name: String
    var imageURL: String?
    var score: Double?
}

struct SavedCountry: Codable, Equatable, Identifiable {
    var id: String { cca2 }
    var cca2: String
    var commonName: String
    var flagPNG: String
    var capital: String
    var region: String
}

// MARK: - FavoritesStore

final class FavoritesStore {
    static let shared = FavoritesStore()
    private init() { load() }

    static let didChangeNotification = Notification.Name("FavoritesStore.didChange")

    private let destKey    = "gz.v2.favorites.destinations"
    private let countryKey = "gz.v2.favorites.countries"

    private(set) var destinations: [SavedDestination] = []
    private(set) var countries:    [SavedCountry]     = []

    // MARK: Destinations

    func isFavourite(destination slug: String) -> Bool {
        destinations.contains { $0.slug == slug }
    }

    func toggle(_ destination: Destination) {
        if let idx = destinations.firstIndex(where: { $0.slug == destination.slug }) {
            destinations.remove(at: idx)
        } else {
            destinations.append(SavedDestination(
                slug: destination.slug,
                name: destination.name,
                imageURL: destination.primaryImageURL,
                score: nil
            ))
        }
        save()
        print("⭐ [FavoritesStore] destination toggled: \(destination.slug) → \(isFavourite(destination: destination.slug))")
        notify()
    }

    // MARK: Countries

    func isFavourite(country code: String) -> Bool {
        countries.contains { $0.cca2 == code }
    }

    func toggle(_ country: Country) {
        if let idx = countries.firstIndex(where: { $0.cca2 == country.cca2 }) {
            countries.remove(at: idx)
        } else {
            countries.append(SavedCountry(
                cca2: country.cca2,
                commonName: country.commonName,
                flagPNG: country.flagPNG,
                capital: country.capitalText,
                region: country.region
            ))
        }
        save()
        print("⭐ [FavoritesStore] country toggled: \(country.cca2) → \(isFavourite(country: country.cca2))")
        notify()
    }

    // MARK: Persistence

    private func save() {
        if let d = try? JSONEncoder().encode(destinations) { UserDefaults.standard.set(d, forKey: destKey) }
        if let c = try? JSONEncoder().encode(countries)    { UserDefaults.standard.set(c, forKey: countryKey) }
    }

    private func load() {
        if let d = UserDefaults.standard.data(forKey: destKey),
           let decoded = try? JSONDecoder().decode([SavedDestination].self, from: d) {
            destinations = decoded
        }
        if let c = UserDefaults.standard.data(forKey: countryKey),
           let decoded = try? JSONDecoder().decode([SavedCountry].self, from: c) {
            countries = decoded
        }
        print("⭐ [FavoritesStore] loaded — \(destinations.count) cities, \(countries.count) countries")
    }

    private func notify() {
        NotificationCenter.default.post(name: FavoritesStore.didChangeNotification, object: self)
    }
}
