import Foundation

// MARK: - Destination

struct Destination: Identifiable, Hashable {
    let id: String          // unique slug, e.g. "amsterdam"
    let slug: String
    let name: String
    let wikiTitle: String   // Wikipedia article title (may differ from name)
    let region: Region
    var imageURL: String?   // loaded lazily from Wikipedia
    var extract: String?    // Wikipedia page extract

    var primaryImageURL: String? { imageURL }

    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (lhs: Destination, rhs: Destination) -> Bool { lhs.id == rhs.id }

    enum Region: String, CaseIterable {
        case europe   = "Avrupa"
        case asia     = "Asya"
        case americas = "Amerika"
        case africa   = "Afrika"
        case oceania  = "Okyanusya"
    }
}

// MARK: - Popular destinations (hardcoded, always available)

extension Destination {
    static let popular: [Destination] = [
        // Europe
        d("amsterdam",    "Amsterdam",    "Amsterdam",          .europe),
        d("barcelona",    "Barcelona",    "Barcelona",          .europe),
        d("berlin",       "Berlin",       "Berlin",             .europe),
        d("copenhagen",   "Copenhagen",   "Copenhagen",         .europe),
        d("dublin",       "Dublin",       "Dublin",             .europe),
        d("florence",     "Florence",     "Florence",           .europe),
        d("istanbul",     "İstanbul",     "Istanbul",           .europe),
        d("lisbon",       "Lizbon",       "Lisbon",             .europe),
        d("london",       "Londra",       "London",             .europe),
        d("madrid",       "Madrid",       "Madrid",             .europe),
        d("paris",        "Paris",        "Paris",              .europe),
        d("prague",       "Prag",         "Prague",             .europe),
        d("rome",         "Roma",         "Rome",               .europe),
        d("stockholm",    "Stokholm",     "Stockholm",          .europe),
        d("vienna",       "Viyana",       "Vienna",             .europe),
        d("zurich",       "Zürih",        "Zürich",             .europe),
        d("athens",       "Atina",        "Athens",             .europe),
        d("budapest",     "Budapeşte",    "Budapest",           .europe),
        d("edinburgh",    "Edinburgh",    "Edinburgh",          .europe),
        d("porto",        "Porto",        "Porto",              .europe),
        d("milan",        "Milano",       "Milan",              .europe),
        d("brussels",     "Brüksel",      "Brussels",           .europe),
        d("venice",       "Venedik",      "Venice",             .europe),
        d("oslo",         "Oslo",         "Oslo",               .europe),
        // Asia
        d("bangkok",      "Bangkok",      "Bangkok",            .asia),
        d("bali",         "Bali",         "Bali",               .asia),
        d("beijing",      "Pekin",        "Beijing",            .asia),
        d("dubai",        "Dubai",        "Dubai",              .asia),
        d("hong-kong",    "Hong Kong",    "Hong Kong",          .asia),
        d("kyoto",        "Kyoto",        "Kyoto",              .asia),
        d("mumbai",       "Mumbai",       "Mumbai",             .asia),
        d("seoul",        "Seul",         "Seoul",              .asia),
        d("singapore",    "Singapur",     "Singapore",          .asia),
        d("tokyo",        "Tokyo",        "Tokyo",              .asia),
        d("taipei",       "Taipei",       "Taipei",             .asia),
        d("kuala-lumpur", "Kuala Lumpur", "Kuala Lumpur",       .asia),
        d("hanoi",        "Hanoi",        "Hanoi",              .asia),
        d("maldives",     "Maldivler",    "Maldives",           .asia),
        // Americas
        d("buenos-aires", "Buenos Aires", "Buenos Aires",       .americas),
        d("chicago",      "Chicago",      "Chicago",            .americas),
        d("los-angeles",  "Los Angeles",  "Los Angeles",        .americas),
        d("mexico-city",  "Mexico City",  "Mexico City",        .americas),
        d("montreal",     "Montreal",     "Montreal",           .americas),
        d("new-york",     "New York",     "New York City",      .americas),
        d("rio",          "Rio de Janeiro","Rio de Janeiro",    .americas),
        d("san-francisco","San Francisco","San Francisco",      .americas),
        d("toronto",      "Toronto",      "Toronto",            .americas),
        d("vancouver",    "Vancouver",    "Vancouver",          .americas),
        d("havana",       "Havana",       "Havana",             .americas),
        d("cusco",        "Cusco",        "Cusco",              .americas),
        // Africa & Middle East
        d("cape-town",    "Cape Town",    "Cape Town",          .africa),
        d("marrakesh",    "Marakeş",      "Marrakesh",          .africa),
        d("cairo",        "Kahire",       "Cairo",              .africa),
        d("nairobi",      "Nairobi",      "Nairobi",            .africa),
        // Oceania
        d("sydney",       "Sydney",       "Sydney",             .oceania),
        d("melbourne",    "Melbourne",    "Melbourne",          .oceania),
        d("auckland",     "Auckland",     "Auckland",           .oceania),
    ]

    private static func d(_ slug: String, _ name: String, _ wiki: String,
                          _ region: Region) -> Destination {
        Destination(id: slug, slug: slug, name: name, wikiTitle: wiki, region: region)
    }
}
