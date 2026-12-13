import UIKit

final class ArtworkRowCell: UITableViewCell {

    struct Model {
        let artwork: Artwork
        let isFavorite: Bool
    }

    // MARK: - Outlets

    @IBOutlet private weak var artworkImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var priceLabel: UILabel!
    @IBOutlet private weak var favoriteImageView: UIImageView!

    // MARK: - Reuse

    override func prepareForReuse() {
        super.prepareForReuse()
        artworkImageView.cancelArtworkImage()
    }
}

// MARK: - ConfigurableCell

extension ArtworkRowCell: ConfigurableCell {
    func configure(with model: Model) {
        titleLabel.text = model.artwork.title
        subtitleLabel.text = "\(model.artwork.artistName) / \(model.artwork.category)"
        priceLabel.text = model.artwork.price(for: .a4).euroFormatted
        favoriteImageView.isHidden = !model.isFavorite
        artworkImageView.setArtworkImage(from: model.artwork.imageURL)
    }
}
