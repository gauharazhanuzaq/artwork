import UIKit

final class ArtStyleCell: UITableViewCell {

    // MARK: - Outlets

    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
}

// MARK: - ConfigurableCell

extension ArtStyleCell: ConfigurableCell {
    func configure(with style: ArtStyle) {
        titleLabel.text = style.title
        subtitleLabel.text = style.subtitle
    }
}
