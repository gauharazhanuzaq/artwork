import UIKit

/// The small card in the "Curated for you" and "New this season" rows.
final class ArtworkCardCell: UICollectionViewCell {

    // MARK: - Outlets

    @IBOutlet private weak var artworkImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var priceLabel: UILabel!

    // MARK: - Reuse

    override func prepareForReuse() {
        super.prepareForReuse()
        artworkImageView.cancelArtworkImage()
    }
}

// MARK: - ConfigurableCell

extension ArtworkCardCell: ConfigurableCell {
    func configure(with artwork: Artwork) {
        titleLabel.text = artwork.title
        priceLabel.text = artwork.price(for: .a4).euroFormatted
        artworkImageView.setArtworkImage(from: artwork.imageURL)
    }
}
