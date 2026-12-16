import Foundation

struct APIClient {

    private let session: URLSession
    private let decoder = JSONDecoder()
    private let timeout: TimeInterval = 30

    init(session: URLSession = .shared) {
        self.session = session
    }

    func request<Response: Decodable>(
        _ endpoint: Endpoint,
        completion: @escaping (Result<Response, APIError>) -> Void
    ) {
        guard let url = endpoint.url else {
            completion(.failure(.invalidURL))
            return
        }
        let request = URLRequest(url: url, timeoutInterval: timeout)
        let task = session.dataTask(with: request) { data, response, error in
            let result: Result<Response, APIError> = decode(data: data, response: response, error: error)
            DispatchQueue.main.async {
                completion(result)
            }
        }
        task.resume()
    }

    // MARK: - Private

    private func decode<Response: Decodable>(
        data: Data?,
        response: URLResponse?,
        error: Error?
    ) -> Result<Response, APIError> {
        if let error {
            return .failure(.network(error))
        }
        guard let httpResponse = response as? HTTPURLResponse, let data else {
            return .failure(.invalidResponse)
        }
        guard (200..<300).contains(httpResponse.statusCode) else {
            return .failure(.badStatus(code: httpResponse.statusCode))
        }
        do {
            return .success(try decoder.decode(Response.self, from: data))
        } catch {
            return .failure(.decoding(error))
        }
    }
}
