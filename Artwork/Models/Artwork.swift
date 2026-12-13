import Foundation

/// Top-level response of `GET /api/artworks/`.
struct ArtworkResponse: Decodable {
    let data: [Artwork]
}

/// One artwork from the Cleveland Museum of Art Open Access API.
struct Artwork: Codable, Hashable {
    let id: Int
    let title: String
    let creationDate: String?
    let technique: String?
    let type: String?
    let department: String?
    let measurements: String?
    let summary: String?
    let creators: [Creator]?
    let images: ArtworkImages?

    // The API uses snake_case and the word "description", which we rename.
    enum CodingKeys: String, CodingKey {
        case id, title, technique, type, department, measurements, creators, images
        case creationDate = "creation_date"
        case summary = "description"
    }
}

struct Creator: Codable, Hashable {
    /// For example "Louis Hayet (French, 1864–1940)".
    let caption: String?

    enum CodingKeys: String, CodingKey {
        case caption = "description"
    }
}

struct ArtworkImages: Codable, Hashable {
    let web: ArtworkImage?
}

struct ArtworkImage: Codable, Hashable {
    let url: URL
}

// MARK: - Computed properties

extension Artwork {

    var imageURL: URL? {
        images?.web?.url
    }

    /// "Louis Hayet (French, 1864–1940)" becomes "Louis Hayet".
    var artistName: String {
        guard let caption = creators?.first?.caption, !caption.isEmpty else {
            return "Unknown artist"
        }
        guard let bracket = caption.range(of: " (") else { return caption }
        return String(caption[..<bracket.lowerBound])
    }

    var category: String {
        type ?? "Artwork"
    }

    var plainSummary: String {
        summary?.strippingHTML ?? "No description is available for this artwork yet."
    }

    /// The museum has no prices, so a stable price is derived from the id (€ 8 – € 20 for A4).
    private var basePrice: Double {
        Double(8 + id % 13)
    }

    func price(for size: PrintSize) -> Double {
        basePrice * size.priceMultiplier
    }

    /// Label/value pairs shown on the detail screen; empty values are skipped.
    var detailLines: [String] {
        let pairs: [(label: String, value: String?)] = [
            ("Type", type),
            ("Date", creationDate),
            ("Medium", technique),
            ("Original size", measurements),
            ("Department", department)
        ]
        return pairs.compactMap { pair in
            guard let value = pair.value, !value.isEmpty else { return nil }
            return "\(pair.label): \(value)"
        }
    }
}
