import UIKit

final class HomeViewController: StatefulViewController {

    // MARK: - Outlets

    @IBOutlet private weak var heroCollectionView: UICollectionView!
    @IBOutlet private weak var heroPageControl: UIPageControl!
    @IBOutlet private weak var curatedCollectionView: UICollectionView!
    @IBOutlet private weak var newSeasonCollectionView: UICollectionView!
    @IBOutlet private weak var bagButton: UIBarButtonItem!

    // MARK: - Properties

    private let service: ArtworkServicing = ArtworkService()
    private let heroCount = 5
    private var featured: [Artwork] = []
    private var sectionArtworks: [HomeSection: [Artwork]] = [:]

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        loadContent()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateBagBadge()
    }

    // MARK: - Loading

    override func loadContent() {
        render(.loading)
        let group = DispatchGroup()
        var firstError: APIError?

        for section in HomeSection.allCases {
            group.enter()
            service.fetchArtworks(matching: section.query) { [weak self] result in
                switch result {
                case .success(let artworks):
                    self?.store(artworks, for: section)
                case .failure(let error):
                    firstError = firstError ?? error
                }
                group.leave()
            }
        }

        group.notify(queue: .main) { [weak self] in
            self?.finishLoading(error: firstError)
        }
    }

    private func store(_ artworks: [Artwork], for section: HomeSection) {
        switch section {
        case .curated:
            // The first few highlights become the hero carousel.
            featured = Array(artworks.prefix(heroCount))
            sectionArtworks[.curated] = Array(artworks.dropFirst(heroCount))
        case .newSeason:
            sectionArtworks[.newSeason] = artworks
        }
    }

    private func finishLoading(error: APIError?) {
        if let error {
            render(.failed(message: error.userMessage))
            return
        }
        guard !featured.isEmpty else {
            render(.empty(message: "No artworks to show right now."))
            return
        }
        heroPageControl.numberOfPages = featured.count
        heroPageControl.currentPage = 0
        [heroCollectionView, curatedCollectionView, newSeasonCollectionView].forEach { $0?.reloadData() }
        render(.loaded)
    }

    // MARK: - StatefulViewController

    override func cartDidChange() {
        updateBagBadge()
    }

    private func updateBagBadge() {
        let count = CartStore.shared.itemCount
        if #available(iOS 26.0, *) {
            bagButton.badge = count > 0 ? .count(count) : nil
        } else {
            bagButton.image = UIImage(systemName: count > 0 ? "bag.fill" : "bag")
        }
        bagButton.accessibilityValue = "\(count) items"
    }

    // MARK: - Actions

    @IBAction private func searchTapped(_ sender: UIBarButtonItem) {
        let navigations = tabBarController?.viewControllers?.compactMap { $0 as? UINavigationController } ?? []
        guard let tabBarController,
              let stylesNavigation = navigations.first(where: { $0.viewControllers.first is ArtStylesViewController }),
              let styles = stylesNavigation.viewControllers.first as? ArtStylesViewController else { return }
        tabBarController.selectedViewController = stylesNavigation
        styles.focusSearch()
    }

    @IBAction private func favoritesTapped(_ sender: UIBarButtonItem) {
        showArtworkList(source: .favorites)
    }

    @IBAction private func bagTapped(_ sender: UIBarButtonItem) {
        let cart = UIStoryboard.main.instantiate(CartViewController.self)
        navigationController?.pushViewController(cart, animated: true)
    }

    @IBAction private func seeMoreTapped(_ sender: UIButton) {
        guard let section = HomeSection(rawValue: sender.tag) else { return }
        showArtworkList(source: .remote(title: section.title, query: section.query))
    }

    // MARK: - Helpers

    private func artworks(in collectionView: UICollectionView) -> [Artwork] {
        if collectionView === heroCollectionView {
            return featured
        }
        let section: HomeSection = collectionView === curatedCollectionView ? .curated : .newSeason
        return sectionArtworks[section] ?? []
    }
}

// MARK: - UICollectionViewDataSource

extension HomeViewController: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        artworks(in: collectionView).count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        let artwork = artworks(in: collectionView)[indexPath.item]
        if collectionView === heroCollectionView {
            let cell = collectionView.dequeueCell(HeroCell.self, for: indexPath)
            cell.configure(with: artwork)
            return cell
        }
        let cell = collectionView.dequeueCell(ArtworkCardCell.self, for: indexPath)
        cell.configure(with: artwork)
        return cell
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension HomeViewController: UICollectionViewDelegateFlowLayout {

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        if collectionView === heroCollectionView {
            return collectionView.bounds.size
        }
        return (collectionViewLayout as? UICollectionViewFlowLayout)?.itemSize ?? .zero
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let artwork = artworks(in: collectionView)[indexPath.item]
        showDetail(for: artwork, presentation: .modal)
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard scrollView === heroCollectionView, scrollView.bounds.width > 0 else { return }
        let page = Int((scrollView.contentOffset.x / scrollView.bounds.width).rounded())
        heroPageControl.currentPage = page
    }
}
