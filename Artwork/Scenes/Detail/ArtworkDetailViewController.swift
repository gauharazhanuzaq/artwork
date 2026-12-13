import UIKit

/// Custom delegate: sends what the user did on the detail screen back to the screen that opened it.
@MainActor
protocol ArtworkDetailViewControllerDelegate: AnyObject {
    func artworkDetail(_ controller: ArtworkDetailViewController, didAddToBag item: CartItem)
    func artworkDetail(_ controller: ArtworkDetailViewController, didChangeFavoriteFor artwork: Artwork)
}

/// The product page: the full artwork, print size picker and "Add to bag".
final class ArtworkDetailViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var artworkImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var favoriteButton: UIButton!
    @IBOutlet private weak var artistLabel: UILabel!
    @IBOutlet private weak var priceLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var sizeSegmentedControl: UISegmentedControl!
    @IBOutlet private weak var detailsLabel: UILabel!
    @IBOutlet private weak var addToBagButton: UIButton!

    // MARK: - Properties

    /// Set by the presenting screen (data passed forward).
    var artwork: Artwork?
    weak var delegate: ArtworkDetailViewControllerDelegate?

    private var selectedSize: PrintSize = .a4
    private let addToBagTitle = "Add to bag"

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        addCloseButtonIfPresentedModally()
        sizeSegmentedControl.applySelectedTextStyle()
        populate()
    }

    // MARK: - Setup

    private func populate() {
        guard let artwork else { return }
        titleLabel.text = artwork.title
        artistLabel.text = artwork.artistName
        descriptionLabel.text = artwork.plainSummary
        detailsLabel.text = artwork.detailLines.joined(separator: "\n")
        artworkImageView.setArtworkImage(from: artwork.imageURL)
        sizeSegmentedControl.selectedSegmentIndex = PrintSize.allCases.firstIndex(of: selectedSize) ?? 0
        updatePrice()
        updateFavoriteButton()
    }

    private func addCloseButtonIfPresentedModally() {
        guard navigationController?.viewControllers.first === self, presentingViewController != nil else { return }
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            systemItem: .close,
            primaryAction: UIAction { [weak self] _ in
                self?.dismiss(animated: true)
            }
        )
    }

    private func updatePrice() {
        guard let artwork else { return }
        priceLabel.text = artwork.price(for: selectedSize).euroFormatted
    }

    private func updateFavoriteButton() {
        guard let artwork else { return }
        let isFavorite = FavoritesStore.shared.contains(artwork)
        favoriteButton.setImage(UIImage(systemName: isFavorite ? "heart.fill" : "heart"), for: .normal)
        favoriteButton.accessibilityLabel = isFavorite ? "Remove from favorites" : "Add to favorites"
    }

    // MARK: - Actions

    @IBAction private func sizeChanged(_ sender: UISegmentedControl) {
        let sizes = PrintSize.allCases
        guard sizes.indices.contains(sender.selectedSegmentIndex) else { return }
        selectedSize = sizes[sender.selectedSegmentIndex]
        updatePrice()
    }

    @IBAction private func favoriteTapped(_ sender: UIButton) {
        guard let artwork else { return }
        FavoritesStore.shared.toggle(artwork)
        updateFavoriteButton()
        delegate?.artworkDetail(self, didChangeFavoriteFor: artwork)
    }

    @IBAction private func addToBagTapped(_ sender: UIButton) {
        guard let artwork else { return }
        let item = CartItem(artwork: artwork, size: selectedSize, quantity: 1)
        delegate?.artworkDetail(self, didAddToBag: item)
        showAddedConfirmation()
    }

    private func showAddedConfirmation() {
        addToBagButton.setTitle("Added to bag ✓", for: .normal)
        addToBagButton.isEnabled = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak self] in
            guard let self else { return }
            addToBagButton.setTitle(addToBagTitle, for: .normal)
            addToBagButton.isEnabled = true
        }
    }
}
