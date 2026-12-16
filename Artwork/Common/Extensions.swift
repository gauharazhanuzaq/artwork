import UIKit
import Kingfisher

// MARK: - Formatting

extension Double {
    var euroFormatted: String {
        String(format: "€ %.2f", self)
    }
}

extension String {
    var strippingHTML: String {
        replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isValidEmail: Bool {
        range(of: #"^[^@\s]+@[^@\s]+\.[^@\s]+$"#, options: .regularExpression) != nil
    }
}

// MARK: - Images (Kingfisher)

extension UIImageView {
    func setArtworkImage(from url: URL?) {
        kf.indicatorType = .activity
        kf.setImage(with: url, options: [.transition(.fade(0.2))])
    }
    func cancelArtworkImage() {
        kf.cancelDownloadTask()
        image = nil
    }
}

// MARK: - Storyboard

extension UIStoryboard {
    static let main = UIStoryboard(name: "Main", bundle: nil)

    func instantiate<ViewController: UIViewController>(_ type: ViewController.Type) -> ViewController {
        instantiateViewController(identifier: String(describing: type))
    }
}

// MARK: - Segmented control

extension UISegmentedControl {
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
