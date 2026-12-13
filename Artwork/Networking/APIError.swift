import Foundation

enum APIError: Error {
    case invalidURL
    case network(Error)
    case invalidResponse
    case badStatus(code: Int)
    case decoding(Error)

    /// Text that is safe to show to the user.
    var userMessage: String {
        switch self {
        case .invalidURL, .invalidResponse:
            return "Something went wrong. Please try again."
        case .network:
            return "No connection. Check your internet and try again."
        case .badStatus(let code):
            return "The museum server answered with error \(code). Please try again later."
        case .decoding:
            return "We couldn't read the museum's answer. Please try again later."
        }
    }
}
