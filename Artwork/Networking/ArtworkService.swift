import Foundation

/// View controllers depend on this protocol, not on URLSession,
/// so networking stays out of them and can be replaced in tests.
protocol ArtworkServicing {
    func fetchArtworks(
        matching query: ArtworkQuery,
        completion: @escaping (Result<[Artwork], APIError>) -> Void
    )
}

struct ArtworkService: ArtworkServicing {

    private let client: APIClient

    init(client: APIClient = APIClient()) {
        self.client = client
    }

    func fetchArtworks(
        matching query: ArtworkQuery,
        completion: @escaping (Result<[Artwork], APIError>) -> Void
    ) {
        client.request(.artworks(query)) { (result: Result<ArtworkResponse, APIError>) in
            // Only keep artworks we can actually show a picture for.
            completion(result.map { response in
                response.data.filter { $0.imageURL != nil }
            })
        }
    }
}
