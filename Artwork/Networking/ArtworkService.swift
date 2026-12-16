import Foundation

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
            completion(result.map { response in
                response.data.filter { $0.imageURL != nil }
            })
        }
    }
}
