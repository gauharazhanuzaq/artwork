import Foundation

enum APIError: Error {
    case invalidURL
    case network(Error)
    case invalidResponse
    case badStatus(code: Int)
    case decoding(Error)

    var userMessage: String {
        switch self {
        case .invalidURL, .invalidResponse:
            return "Something went wrong. Please try again."
        case .network(let error):
            return networkMessage(for: error)
        case .badStatus(let code) where (500..<600).contains(code):
            return "The museum server is not responding right now (error \(code)). Please try again in a minute."
        case .badStatus(let code):
            return "The museum server answered with error \(code). Please try again later."
        case .decoding:
            return "We couldn't read the museum's answer. Please try again later."
        }
    }

    private func networkMessage(for error: Error) -> String {
        guard let urlError = error as? URLError else {
            return "Something went wrong. Please try again."
        }
        switch urlError.code {
        case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed:
            return "No internet connection. Check your connection and try again."
        case .timedOut:
            return "The museum server is taking too long to answer. Please try again."
        case .cannotFindHost, .cannotConnectToHost, .dnsLookupFailed:
            return "Can't reach the museum server right now. Please try again later."
        default:
            return "A network error occurred. Please try again."
        }
    }
}
