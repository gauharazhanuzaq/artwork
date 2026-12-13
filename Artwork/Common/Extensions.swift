import UIKit
import Kingfisher

// MARK: - Formatting

extension Double {
    /// 12 -> "€ 12.00", as in the design.
    var euroFormatted: String {
        String(format: "€ %.2f", self)
    }
}

extension String {
    /// The API's descriptions contain tags such as <em>; remove them for UILabel.
    var strippingHTML: String {
        replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

// MARK: - Images (Kingfisher)

extension UIImageView {
    /// Downloads and caches the image. Kingfisher ties the download to this image view,
    /// so a reused cell never shows the previous row's picture.
    func setArtworkImage(from url: URL?) {
        kf.indicatorType = .activity
        kf.setImage(with: url, options: [.transition(.fade(0.2))])
    }

    /// Call from prepareForReuse().
    func cancelArtworkImage() {
        kf.cancelDownloadTask()
        image = nil
    }
}

// MARK: - Storyboard

extension UIStoryboard {
    static let main = UIStoryboard(name: "Main", bundle: nil)

    /// The storyboard ID of each scene equals its class name.
    func instantiate<ViewController: UIViewController>(_ type: ViewController.Type) -> ViewController {
        instantiateViewController(identifier: String(describing: type))
    }
}

// MARK: - Segmented control

extension UISegmentedControl {
    /// White text on the selected (brand-red) segment. Text colors can't be set in Interface Builder.
    func applySelectedTextStyle() {
        setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
    }
}

// MARK: - Alerts

extension UIViewController {
    func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
