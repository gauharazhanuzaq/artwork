import Foundation

struct ArtworkResponse: Decodable {
    let data: [Artwork]
}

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

    enum CodingKeys: String, CodingKey {
        case id, title, technique, type, department, measurements, creators, images
        case creationDate = "creation_date"
        case summary = "description"
    }
}

struct Creator: Codable, Hashable {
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

    private var basePrice: Double {
        Double(8 + id % 13)
    }

    func price(for size: PrintSize) -> Double {
        basePrice * size.priceMultiplier
    }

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
