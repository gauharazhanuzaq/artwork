import Foundation

/// What a screen that loads data is currently showing.
enum ViewState: Equatable {
    case loading
    case loaded
    case empty(message: String)
    case failed(message: String)
}
