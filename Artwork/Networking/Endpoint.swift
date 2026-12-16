import Foundation

struct ArtworkQuery {
    var searchText: String?
    var type: String?
    var highlightsOnly = false
    var limit = 30
}

struct Endpoint {
    let path: String
    let queryItems: [URLQueryItem]

    private static let host = "openaccess-api.clevelandart.org"

    var url: URL? {
        var components = URLComponents()
        components.scheme = "https"
        components.host = Endpoint.host
        components.path = "/api" + path
        components.queryItems = queryItems.isEmpty ? nil : queryItems
        return components.url
    }

    static func artworks(_ query: ArtworkQuery) -> Endpoint {
        var items = [
            URLQueryItem(name: "has_image", value: "1"),
            URLQueryItem(name: "limit", value: String(query.limit))
        ]
        if let searchText = query.searchText {
            items.append(URLQueryItem(name: "q", value: searchText))
        }
        if let type = query.type {
            items.append(URLQueryItem(name: "type", value: type))
        }
        if query.highlightsOnly {
            items.append(URLQueryItem(name: "highlight", value: "1"))
        }
        return Endpoint(path: "/artworks/", queryItems: items)
    }
}
