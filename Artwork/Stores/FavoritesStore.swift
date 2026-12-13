import Foundation

/// Saved artworks, kept in UserDefaults so they survive a relaunch.
/// A class for the same reason as CartStore: one shared list for the whole app.
@MainActor
final class FavoritesStore {

    static let shared = FavoritesStore()

    private(set) var artworks: [Artwork]

    private let defaults: UserDefaults
    private let storageKey = "favoriteArtworks"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: storageKey),
           let saved = try? JSONDecoder().decode([Artwork].self, from: data) {
            artworks = saved
        } else {
            artworks = []
        }
    }

    func contains(_ artwork: Artwork) -> Bool {
        artworks.contains { $0.id == artwork.id }
    }

    /// Returns true when the artwork is a favorite after the call.
    @discardableResult
    func toggle(_ artwork: Artwork) -> Bool {
        if let index = artworks.firstIndex(where: { $0.id == artwork.id }) {
            artworks.remove(at: index)
        } else {
            artworks.insert(artwork, at: 0)
        }
        save()
        return contains(artwork)
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(artworks) else { return }
        defaults.set(data, forKey: storageKey)
    }
}
