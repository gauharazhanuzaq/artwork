import Foundation

struct UserProfile: Codable, Equatable {
    var name: String
    var email: String
    var address: String

    static let empty = UserProfile(name: "", email: "", address: "")

    var isEmpty: Bool {
        name.isEmpty && email.isEmpty && address.isEmpty
    }

    var displayName: String {
        name.isEmpty ? "Art lover" : name
    }

    var initials: String {
        let letters = name
            .split(separator: " ")
            .prefix(2)
            .compactMap { $0.first }
        return letters.isEmpty ? "?" : String(letters).uppercased()
    }
}
