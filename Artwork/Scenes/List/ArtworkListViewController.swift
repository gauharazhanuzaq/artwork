import UIKit

/// A vertical list of artworks: one art style, a "See more" section, or the favorites.
final class ArtworkListViewController: StatefulViewController {

    enum Source {
        case remote(title: String, query: ArtworkQuery)
        case favorites

        var title: String {
            switch self {
            case .remote(let title, _): return title
            case .favorites: return "Favorites"
            }
        }
    }

    // MARK: - Outlets

    @IBOutlet private weak var tableView: UITableView!

    // MARK: - Properties

    /// Set by the previous screen before this one is shown (data passed forward).
    var source: Source = .favorites

    private let service: ArtworkServicing = ArtworkService()
    private var artworks: [Artwork] = []

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = source.title
        tableView.rowHeight = UITableView.automaticDimension
        loadContent()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Hearts may have changed on another screen.
        favoritesDidChange()
    }

    // MARK: - Loading

    override func loadContent() {
        switch source {
        case .favorites:
            show(FavoritesStore.shared.artworks, emptyMessage: "No favorites yet.\nTap the heart on any artwork to save it here.")
        case .remote(_, let query):
            render(.loading)
            service.fetchArtworks(matching: query) { [weak self] result in
                switch result {
                case .success(let artworks):
                    self?.show(artworks, emptyMessage: "No artworks found for this style.")
                case .failure(let error):
                    self?.render(.failed(message: error.userMessage))
                }
            }
        }
    }

    private func show(_ artworks: [Artwork], emptyMessage: String) {
        self.artworks = artworks
        tableView.reloadData()
        render(artworks.isEmpty ? .empty(message: emptyMessage) : .loaded)
    }

    // MARK: - StatefulViewController

    override func favoritesDidChange() {
        switch source {
        case .favorites:
            loadContent()
        case .remote:
            tableView.reloadData()
        }
    }
}

// MARK: - UITableViewDataSource

extension ArtworkListViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        artworks.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let artwork = artworks[indexPath.row]
        let cell = tableView.dequeueCell(ArtworkRowCell.self, for: indexPath)
        cell.configure(with: ArtworkRowCell.Model(
            artwork: artwork,
            isFavorite: FavoritesStore.shared.contains(artwork)
        ))
        return cell
    }
}

// MARK: - UITableViewDelegate

extension ArtworkListViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        showDetail(for: artworks[indexPath.row], presentation: .push)
    }
}
