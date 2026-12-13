import UIKit

/// Base class for screens that load artworks from the API.
/// It owns the loading / empty / error UI (laid out in each storyboard scene and
/// connected to these inherited outlets), so that logic is written only once.
/// A class because it is a UIKit subclass that other screens inherit from.
class StatefulViewController: UIViewController {

    enum DetailPresentation {
        case push
        case modal
    }

    // MARK: - Outlets

    @IBOutlet private weak var contentContainer: UIView!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var messageStackView: UIStackView!
    @IBOutlet private weak var messageLabel: UILabel!
    @IBOutlet private weak var retryButton: UIButton!

    // MARK: - Methods for subclasses to override

    /// Load (or reload) the screen's data. Called by the Retry button.
    func loadContent() {}

    /// Called after an artwork was added to the bag from the detail screen.
    func cartDidChange() {}

    /// Called after an artwork was saved or removed on the detail screen.
    func favoritesDidChange() {}

    // MARK: - State

    func render(_ state: ViewState) {
        switch state {
        case .loading:
            activityIndicator.startAnimating()
            contentContainer.isHidden = true
            messageStackView.isHidden = true
        case .loaded:
            activityIndicator.stopAnimating()
            contentContainer.isHidden = false
            messageStackView.isHidden = true
        case .empty(let message):
            showMessage(message, canRetry: false)
        case .failed(let message):
            showMessage(message, canRetry: true)
        }
    }

    private func showMessage(_ message: String, canRetry: Bool) {
        activityIndicator.stopAnimating()
        contentContainer.isHidden = true
        messageLabel.text = message
        retryButton.isHidden = !canRetry
        messageStackView.isHidden = false
    }

    // MARK: - Actions

    @IBAction private func retryTapped(_ sender: UIButton) {
        loadContent()
    }

    // MARK: - Navigation

    /// Passes the artwork forward to the detail screen and becomes its delegate.
    func showDetail(for artwork: Artwork, presentation: DetailPresentation) {
        let detail = UIStoryboard.main.instantiate(ArtworkDetailViewController.self)
        detail.artwork = artwork
        detail.delegate = self

        switch presentation {
        case .push:
            navigationController?.pushViewController(detail, animated: true)
        case .modal:
            let navigation = UINavigationController(rootViewController: detail)
            present(navigation, animated: true)
        }
    }

    func showArtworkList(source: ArtworkListViewController.Source) {
        let list = UIStoryboard.main.instantiate(ArtworkListViewController.self)
        list.source = source
        navigationController?.pushViewController(list, animated: true)
    }
}

// MARK: - ArtworkDetailViewControllerDelegate

extension StatefulViewController: ArtworkDetailViewControllerDelegate {

    func artworkDetail(_ controller: ArtworkDetailViewController, didAddToBag item: CartItem) {
        CartStore.shared.add(item)
        cartDidChange()
    }

    func artworkDetail(_ controller: ArtworkDetailViewController, didChangeFavoriteFor artwork: Artwork) {
        favoritesDidChange()
    }
}
