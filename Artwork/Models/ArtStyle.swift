import Foundation

/// The art styles shown on the "Art styles" tab and the API query behind each one.
enum ArtStyle: CaseIterable {
    case abstract
    case minimalism
    case impressionism
    case surrealism
    case contemporary
    case photography

    var title: String {
        switch self {
        case .abstract: return "Abstract"
        case .minimalism: return "Minimalism"
        case .impressionism: return "Impressionism"
        case .surrealism: return "Surrealism"
        case .contemporary: return "Contemporary"
        case .photography: return "Photography"
        }
    }

    var subtitle: String {
        switch self {
        case .abstract: return "Expressive shapes and bold color"
        case .minimalism: return "Simple forms, lasting impact"
        case .impressionism: return "Light, movement and everyday beauty"
        case .surrealism: return "Dreamlike scenes beyond the ordinary"
        case .contemporary: return "Playful icons and vibrant energy"
        case .photography: return "New ways of seeing the world"
        }
    }

    var query: ArtworkQuery {
        switch self {
        case .abstract: return ArtworkQuery(searchText: "abstract", type: "Painting")
        case .minimalism: return ArtworkQuery(searchText: "geometric")
        case .impressionism: return ArtworkQuery(searchText: "impressionism", type: "Painting")
        case .surrealism: return ArtworkQuery(searchText: "dream", type: "Painting")
        case .contemporary: return ArtworkQuery(searchText: "contemporary", type: "Painting")
        case .photography: return ArtworkQuery(type: "Photograph")
        }
    }

    func matches(_ text: String) -> Bool {
        let needle = text.lowercased()
        return title.lowercased().contains(needle) || subtitle.lowercased().contains(needle)
    }
}

/// The two horizontal rows on the Home screen. Raw values match the "See more" button tags.
enum HomeSection: Int, CaseIterable {
    case curated = 0
    case newSeason = 1

    var title: String {
        switch self {
        case .curated: return "Curated for you"
        case .newSeason: return "New this season"
        }
    }

    var query: ArtworkQuery {
        switch self {
        case .curated: return ArtworkQuery(type: "Painting", highlightsOnly: true)
        case .newSeason: return ArtworkQuery(searchText: "flowers", type: "Painting")
        }
    }
}
