import Foundation

enum ViewState: Equatable {
    case loading
    case loaded
    case empty(message: String)
    case failed(message: String)
}
